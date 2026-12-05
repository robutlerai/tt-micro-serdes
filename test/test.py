# SPDX-FileCopyrightText: © 2026 Robutler
# SPDX-License-Identifier: Apache-2.0
#
# The tile's measurements, driven the way the host drives them: two registers written through ui_in, a window with
# the threshold code on the pins, the count read from uo_out. The fast block is its behavioural model
# (src/serdes_fast.v).

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge, RisingEdge

IDLE, SLOW, FAST = 0, 2, 3     # PATH: link off; link on with the 5-stage ring; link on with the 3-stage ring
ERR, ONES, OSC = 0, 2, 3       # SRC
CENTRE = 41                    # ladder code nearest the zero threshold


async def put(dut, value):
    await FallingEdge(dut.clk)
    dut.ui_in.value = value & 0xFF
    await RisingEdge(dut.clk)


async def setup(dut, path, src, trim, tap=0):
    await put(dut, 0x40 | (tap << 2) | path)          # write reg 0: TAP, PATH
    await put(dut, 0x60 | (trim << 2) | src)          # write reg 1: TRIM, SRC
    await put(dut, 0x00)


async def count(dut, thr=CENTRE, cycles=8):
    """Open a window of `cycles` + 0.5 clk periods with the threshold code on the pins. Returns (count, overflow, zero)."""
    await put(dut, 0x80 | thr)                        # counting starts at this rising edge
    await ClockCycles(dut.clk, cycles)                # and stops half a period after the last one: cycles + 0.5 periods
    await put(dut, 0x00)
    await FallingEdge(dut.clk)
    cnt = int(dut.uo_out.value)
    await put(dut, 0x01)
    await FallingEdge(dut.clk)
    st = int(dut.uo_out.value)
    await put(dut, 0x00)
    return cnt, (st >> 6) & 1, (st >> 7) & 1


async def start(dut):
    cocotb.start_soon(Clock(dut.clk, 100, unit="ns").start())
    dut.ui_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 4)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 2)


@cocotb.test()
async def test_reset_and_oscillator(dut):
    await start(dut)
    assert int(dut.uo_out.value) == 0
    # oscillator cycles in 8.5 clk periods (0.85 us), in units of 16. 5-stage range: 0.698 GHz at TRIM 7 -> 37, 0.270 GHz at TRIM 0 -> 14
    await setup(dut, SLOW, OSC, trim=7)
    fast, ovf, _ = await count(dut)
    await setup(dut, SLOW, OSC, trim=0)
    slow, _, _ = await count(dut)
    # 3-stage range: 1.055 GHz at TRIM 7 -> 56; TRIM 0 does not oscillate
    await setup(dut, FAST, OSC, trim=7)
    fast3, _, _ = await count(dut)
    await setup(dut, FAST, OSC, trim=0)
    dead, _, zero = await count(dut)
    dut._log.info(f"oscillator counts: 5 stages TRIM 7 {fast}, TRIM 0 {slow}; 3 stages TRIM 7 {fast3}, TRIM 0 {dead}")
    assert ovf == 0 and abs(fast - 37) <= 2 and abs(slow - 14) <= 2 and abs(fast3 - 56) <= 2 and dead == 0 and zero == 1
    # a longer window overflows the 8-bit counter and says so
    await setup(dut, SLOW, OSC, trim=7)
    _, ovf, zero = await count(dut, cycles=80)
    assert ovf == 1 and zero == 0
    # link off: the oscillator is stopped, nothing counts
    await setup(dut, IDLE, OSC, trim=7)
    off, _, zero = await count(dut)
    assert off == 0 and zero == 1


@cocotb.test()
async def test_eye_monitor(dut):
    await start(dut)
    # 0.70 Gb/s (5-stage range, TRIM 7), sampled late in the bit (tap 5). Centre of the eye: no errors, half the bits are ones.
    await setup(dut, SLOW, ERR, trim=7, tap=5)
    errs, _, zero = await count(dut)
    assert errs == 0 and zero == 1
    # threshold above the eye (code 60: +0.79 V against a level of 0.44 V): the slicer sees a constant 0; no errors are counted
    errs_hi, _, _ = await count(dut, thr=60)
    assert errs_hi == 0
    # threshold below the eye (code 18: -0.79 V): a constant 1, every bit an error
    errs_lo, _, _ = await count(dut, thr=18)
    assert errs_lo > 25
    # the ones count tells the open eye from the constant level
    await setup(dut, SLOW, ONES, trim=7, tap=5)
    ones, _, _ = await count(dut)
    ones_hi, _, _ = await count(dut, thr=60)
    assert 14 <= ones <= 27 and ones_hi == 0
    # sampling in the data transition (3-stage range at 1.05 Gb/s, tap 4 is the sampling point on the data edge): errors
    await setup(dut, FAST, ERR, trim=7, tap=4)
    errs_x, _, _ = await count(dut)
    assert errs_x > 2
    # a small scan across threshold at the centre phase: the eye has a top and a bottom
    height = 0
    for code in range(0, 64, 4):
        await setup(dut, SLOW, ERR, trim=7, tap=5)
        e, _, _ = await count(dut, thr=code, cycles=4)
        await setup(dut, SLOW, ONES, trim=7, tap=5)
        o, _, _ = await count(dut, thr=code, cycles=4)
        if e == 0 and o > 0:
            height += 1
    dut._log.info(f"eye height at tap 5: {height} of 16 scanned codes")
    assert 4 <= height <= 6                              # levels of +-0.44 V: codes 32 to 48 lie inside, 5 of the 16 scanned
    # every setting that oscillates passes at some tap: the link is error-free up to the oscillator's top rate (1.05 Gb/s, 3-stage range,
    # TRIM 7); the rate limit of the link lies above what the oscillator can set
    async def passes(trim):
        for tap in range(8):
            await setup(dut, FAST, ERR, trim=trim, tap=tap)
            e, _, _ = await count(dut, cycles=4)
            await setup(dut, FAST, ONES, trim=trim, tap=tap)
            o, _, _ = await count(dut, cycles=4)
            if e == 0 and 8 < o < 34:
                return True
        return False
    assert await passes(1) and await passes(7)
