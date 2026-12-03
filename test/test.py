# SPDX-FileCopyrightText: © 2026 Robutler
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles


def lock(dut):
    return (int(dut.uo_out.value) >> 1) & 1


def errs(dut):
    return int(dut.uo_out.value) >> 2


async def reset(dut, ui=0):
    clock = Clock(dut.clk, 100, unit="ns")
    cocotb.start_soon(clock.start())
    dut.ui_in.value = ui
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 5)
    dut.rst_n.value = 1


def prbs7(n):
    s = 0x7F
    out = []
    for _ in range(n):
        b = ((s >> 6) ^ (s >> 5)) & 1
        out.append(b)
        s = ((s << 1) | b) & 0x7F
    return out


@cocotb.test()
async def test_tx_is_prbs7(dut):
    await reset(dut)
    await ClockCycles(dut.clk, 1, rising=False)
    seen = []
    for _ in range(40):
        seen.append(int(dut.uo_out.value) & 1)
        await ClockCycles(dut.clk, 1, rising=False)
    ref = prbs7(200)
    assert any(ref[i:i + 40] == seen for i in range(127)), f"not a PRBS-7 window: {seen}"


@cocotb.test()
async def test_lock_inject_clear_break(dut):
    await reset(dut)
    await ClockCycles(dut.clk, 40)
    assert lock(dut) == 1, "no lock after 40 bits"
    assert errs(dut) == 0

    # One flipped bit counts three times in a self-synchronising checker
    dut.ui_in.value = 0b001
    await ClockCycles(dut.clk, 2)
    dut.ui_in.value = 0
    await ClockCycles(dut.clk, 12)
    assert errs(dut) == 3, f"inject: {errs(dut)} errors, expected 3"
    await ClockCycles(dut.clk, 20)
    assert lock(dut) == 1, "no relock after the injected error"

    dut.ui_in.value = 0b010
    await ClockCycles(dut.clk, 2)
    dut.ui_in.value = 0
    await ClockCycles(dut.clk, 1)
    assert errs(dut) == 0, "clear"

    # Broken channel: every bit is an error, the counter saturates at 63
    dut.ui_in.value = 0b100
    await ClockCycles(dut.clk, 100)
    assert lock(dut) == 0
    assert errs(dut) == 63, f"break: {errs(dut)}"


@cocotb.test()
async def test_slow_rate(dut):
    # Bit period 8 clocks: still locks, and one injection still counts three
    await reset(dut, ui=0b11000)
    await ClockCycles(dut.clk, 8 * 40)
    assert lock(dut) == 1
    assert errs(dut) == 0
    dut.ui_in.value = 0b11001
    await ClockCycles(dut.clk, 3)
    dut.ui_in.value = 0b11000
    await ClockCycles(dut.clk, 8 * 12)
    assert errs(dut) == 3, f"slow inject: {errs(dut)}"
