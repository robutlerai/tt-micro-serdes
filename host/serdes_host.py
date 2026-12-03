# SPDX-License-Identifier: Apache-2.0
"""Host side of the serdes tile: registers, windows and the measurements, over a transport.
A transport has set_ui(byte), clock(cycles) and read_uo(). `TwinTransport` is the behavioural twin; the Tiny Tapeout
demo board transport takes the same three calls."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from twin_tables import TABLES

IDLE, SLOW, FAST = 0, 2, 3       # PATH: link off; link on with the ring of 5 stages; link on with the ring of 3 stages
ERR, ONES, OSC = 0, 2, 3         # SRC: bit errors, received ones, oscillator cycles
CENTRE = 41                      # ladder code nearest the zero threshold (simulated: between 40 and 41 at every corner)


def threshold_v(code, corner="tt"):
    """Slicer threshold of a ladder code in volts (differential), from the simulated curve of that corner. The curve is
    not a straight line: about 42 mV per code around the centre, flat below code 16."""
    return TABLES[corner]["thr_mv"][code] / 1000.0


class TwinTransport:
    def __init__(self, corner="tt", clk_hz=10e6):
        from twin_model import Twin
        self.t = Twin(corner, clk_hz)
        self.clk_hz = clk_hz

    def set_ui(self, v): self.t.set_ui(v)
    def clock(self, n=1): self.t.clock(n)
    def read_uo(self): return self.t.read_uo()


class BoardTransport:
    """Tiny Tapeout demo board (ui_in, clk and uo_out through the board's controller). Filled in when silicon arrives."""
    def __init__(self, *a, **k): raise NotImplementedError("demo board transport: not written yet")


class Serdes:
    def __init__(self, transport, clk_hz=10e6):
        self.x, self.clk_hz = transport, clk_hz

    def _put(self, value):
        """Change ui_in (clk is low between calls), then one rising edge."""
        self.x.set_ui(value)
        self.x.clock(1)

    def setup(self, path, src, trim, tap=0):
        self._put(0x40 | (tap << 2) | path)        # reg 0: TAP, PATH
        self._put(0x60 | (trim << 2) | src)        # reg 1: TRIM, SRC
        self._put(0x00)

    def count(self, thr=CENTRE, cycles=8):
        """Events in a window of `cycles` + 0.5 clk periods with threshold code `thr` on the pins.
        Returns (events, overflow). One count is 16 events; the counter holds 255 counts."""
        self._put(0x80 | thr)
        self.x.clock(cycles)
        self._put(0x00)
        cnt = self.x.read_uo()
        self._put(0x01)
        st = self.x.read_uo()
        self._put(0x00)
        return 16 * cnt, (st >> 6) & 1

    def window_s(self, cycles=8):
        return (cycles + 0.5) / self.clk_hz

    def osc_hz(self, path, trim, cycles=8):
        """Oscillator frequency at a range (SLOW or FAST) and TRIM code; 0 = that code does not oscillate."""
        self.setup(path, OSC, trim)
        n, ovf = self.count(cycles=cycles)
        while ovf and cycles > 1:                      # the 8-bit count overflowed: halve the window
            cycles //= 2
            n, ovf = self.count(cycles=cycles)
        return n / self.window_s(cycles)

    def rates(self):
        """Every oscillating setting in frequency order: [(Hz, path, trim)]. Codes that do not oscillate count 0 and
        are skipped."""
        out = [(self.osc_hz(path, trim), path, trim) for path in (SLOW, FAST) for trim in range(8)]
        return sorted(r for r in out if r[0] > 0)

    def passes(self, path, trim, hz, cycles=4):
        """A setting passes when some tap at the centre threshold has no errors on a toggling stream."""
        bits = hz * self.window_s(cycles)
        for tap in range(8):
            self.setup(path, ERR, trim, tap)
            e, _ = self.count(CENTRE, cycles)
            self.setup(path, ONES, trim, tap)
            o, _ = self.count(CENTRE, cycles)
            if e == 0 and 0.2 * bits < o < 0.8 * bits:
                return True
        return False

    def eye_scan(self, path, trim, cycles=4):
        """The 2D eye: error count and received-ones count at every phase tap (8) and threshold code (64).
        Returns {'errors': [code][tap], 'ones': [code][tap], 'bits': window bits}."""
        err = [[0] * 8 for _ in range(64)]
        ones = [[0] * 8 for _ in range(64)]
        for tap in range(8):
            self.setup(path, ERR, trim, tap)
            for code in range(64):
                err[code][tap], _ = self.count(code, cycles)
            self.setup(path, ONES, trim, tap)
            for code in range(64):
                ones[code][tap], _ = self.count(code, cycles)
        bits = self.osc_hz(path, trim) * self.window_s(cycles)
        return dict(errors=err, ones=ones, bits=bits)

    @staticmethod
    def eye_opening(scan):
        """Open points: no errors and the stream toggles (ones between 20 % and 80 % of the bits).
        Returns (width in taps, height in codes) of the largest open run through the best point."""
        e, o, bits = scan["errors"], scan["ones"], scan["bits"]
        ok = [[e[c][p] == 0 and 0.2 * bits < o[c][p] < 0.8 * bits for p in range(len(e[0]))] for c in range(64)]
        best = (0, 0)
        for p in range(len(e[0])):
            run = mx = 0
            for c in range(64):
                run = run + 1 if ok[c][p] else 0
                mx = max(mx, run)
            best = max(best, (mx, p))
        height, p0 = best
        width = 0
        if height:
            mid = [c for c in range(64) if ok[c][p0]]
            c0 = mid[len(mid) // 2]
            run = 0
            for p in range(len(e[0])):
                run = run + 1 if ok[c0][p] else 0
                width = max(width, run)
        return width, height

    def max_rate(self, cycles=4):
        """Lock, then find the rate limit. The link is first locked at the slowest oscillating setting of the 5-stage
        range; then every oscillating setting of both ranges is tried in frequency order. Returns
        dict(sweep=[(Hz, path, trim, passed)], last_pass=Hz, first_fail=Hz or None): the limit lies between the two."""
        sweep = [(hz, path, trim, self.passes(path, trim, hz, cycles)) for hz, path, trim in self.rates()]
        last_pass, first_fail = 0.0, None
        for hz, _, _, ok in sweep:
            if ok and first_fail is None:
                last_pass = hz
            elif not ok and first_fail is None and last_pass:
                first_fail = hz
        return dict(sweep=sweep, last_pass=last_pass, first_fail=first_fail)
