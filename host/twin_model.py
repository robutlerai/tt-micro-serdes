# SPDX-License-Identifier: Apache-2.0
"""Behavioural twin of the tile at pin level: the same two registers, window and count as src/project.v, with the fast
block modelled as in src/serdes_fast.v. Parameters are fitted to the transistor-level corner simulations; PARAMS
holds one set per corner. Used by the host scripts through TwinTransport, so a script runs unchanged on silicon."""
import math

from twin_tables import TABLES

# Per corner: the tables of twin_tables.py plus the slicer's noise, offset and the clock jitter (not corner-fitted).
PARAMS = {c: dict(t, noise=0.008, offset=0.0, jitter=6e-12) for c, t in TABLES.items()}


class Fast:
    def __init__(self, p, seed=1):
        self.p = p
        self.g = 0x7F
        self.r = 0
        self.pp = self.err_m = 0
        self.v_end = 0.0
        self.rng = seed * 2654435761 % (1 << 32) or 1
        self.div = 0

    def _rand(self):
        x = self.rng
        x ^= (x << 13) & 0xFFFFFFFF
        x ^= x >> 17
        x ^= (x << 5) & 0xFFFFFFFF
        self.rng = x
        return x / 4294967296.0

    def _gauss(self):
        return (self._rand() + self._rand() + self._rand() + self._rand() - 2.0) * 1.732

    def freq(self, path, trim):
        """Oscillator frequency: on when PATH[1] is set; PATH[0] picks the 3-stage (fast) or 5-stage (slow) range.
        0 = off, or a TRIM code that does not oscillate."""
        if not path & 2:
            return 0.0
        return 1e9 * self.p["f3" if path & 1 else "f5"][trim]

    def threshold(self, code):
        return self.p["thr_mv"][code] / 1000.0

    def run(self, nbits, c):
        """Advance nbits bits with configuration c; return the number of selected events."""
        p = self.p
        ui = 1.0 / self.freq(c["path"], c["trim"])
        src = c["src"]
        bad = 1.0 / ui > p["f_max_nrz"]
        thr_v = self.threshold(c["thr"])
        x0 = c["tap"] * p["tap"] - p["td"]
        events = 0
        for _ in range(nbits):
            sel = self.err_m if src == 0 else (self.r & 1) if src == 2 else int(src == 3)
            events += sel
            m = self.g & 1
            self.g = 0x7F if c["seed"] else ((self.g << 1) | (((self.g >> 6) ^ (self.g >> 5)) & 1)) & 0x7F
            sw = p["swing"]
            target = sw if m else -sw
            x = (x0 + p["jitter"] * self._gauss()) % ui
            v = target + (self.v_end - target) * math.exp(-x / p["tau"]) + p["noise"] * self._gauss() + p["offset"]
            self.v_end = target + (self.v_end - target) * math.exp(-ui / p["tau"])
            rm = int(self._rand() > 0.5) if bad else int(v > thr_v)
            r = self.r
            self.err_m = (r & 1) ^ self.pp
            self.pp = ((r >> 5) ^ (r >> 6)) & 1
            self.r = ((r << 1) | rm) & 0x7F
        return events


class Twin:
    """Pin-level twin: set ui_in, pulse clk, read uo_out. The host changes ui_in while clk is low, as on silicon."""

    def __init__(self, corner="tt", clk_hz=10e6, seed=1):
        self.fast = Fast(PARAMS[corner], seed)
        self.clk_period = 1.0 / clk_hz
        self.r0 = self.r1 = 0
        self.ui = 0
        self.run_q = 0
        self.cnt = 0
        self.ovf = 0
        self.frac = 0.0

    def cfg(self):
        return dict(thr=self.ui & 0x3F, tap=self.r0 >> 2, path=self.r0 & 3, trim=self.r1 >> 2, src=self.r1 & 3,
                    seed=0 if self.ui & 0x80 else 1)

    def _advance(self, seconds, gate):
        c = self.cfg()
        f = self.fast.freq(c["path"], c["trim"])
        if f <= 0:
            return
        self.frac += f * seconds
        n = int(self.frac)
        self.frac -= n
        ev = self.fast.run(n, c)
        if gate:
            self.fast.div += ev
            k, self.fast.div = divmod(self.fast.div, 16)
            self.cnt += k
            if self.cnt > 0xFF:
                self.cnt &= 0xFF
                self.ovf = 1

    def set_ui(self, value):
        """ui_in changes while clk is low: the half period that just passed ran with the old pins."""
        old_run = self.ui >> 7
        self._advance(self.clk_period / 2, old_run and self.run_q)
        self.ui = value & 0xFF
        if (self.ui >> 7) and not old_run and not self.run_q:
            self.cnt, self.ovf, self.fast.div = 0, 0, 0          # the counter clears when ui_in[7] rises

    def clock(self, cycles=1):
        for i in range(cycles):
            if i:
                self._advance(self.clk_period / 2, (self.ui >> 7) and self.run_q)   # the low half between two edges
            run = self.ui >> 7
            self.run_q = run
            if not run and (self.ui & 0x40):                    # write: the addressed latch follows ui_in[4:0]
                if self.ui & 0x20:
                    self.r1 = self.ui & 0x1F
                else:
                    self.r0 = self.ui & 0x1F
            self._advance(self.clk_period / 2, run and self.run_q)                   # the high half

    def read_uo(self):
        if self.ui & 1 and not self.ui & 0xC0:
            zero = int(self.cnt == 0 and not self.ovf)
            return (zero << 7) | (self.ovf << 6) | (self.run_q << 5)
        return self.cnt & 0xFF
