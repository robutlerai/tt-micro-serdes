/*
 * Copyright (c) 2026 Robutler
 * SPDX-License-Identifier: Apache-2.0
 *
 * tt_um_robutler_serdes: a serializer/deserializer test tile with an on-chip eye monitor.
 *
 * A fast block (serdes_fast: on-chip oscillator, PRBS-7 generator, current-mode driver, on-chip channel, clocked
 * slicers, self-synchronising checker) runs far above the pin rate. This module is the slow side: two 5-bit
 * configuration registers, one gated event counter and the readout. Every measurement is a count of fast events
 * during a window that the host times in clk cycles.
 *
 * The eye monitor: the host sets the sampling phase (TAP: delay-line tap), opens a window with the slicer threshold
 * (THR: ladder code) on the pins and reads the error count. Sweeping TAP x THR gives the 2D eye. Counting
 * received ones (SRC = 2) at the same point tells an open eye from a slicer that sees a constant level.
 *
 * Pins (micro tile: clk, rst_n, ui_in, uo_out only). The host changes ui_in only while clk is low.
 *   ui_in[7] = 1  WINDOW: the event counter runs and ui_in[5:0] is the slicer threshold code THR, taken straight from
 *                 the pins (no register). The ladder drives one side of the slicer's threshold pair against a fixed
 *                 reference: the threshold is 0 at code 40 to 41, about 42 mV per code around it (36 to 47 over
 *                 corners), from about -0.8 V to +0.9 V; codes 0 to 15 sit at the lower limit. The host uses the
 *                 simulated curve (host/twin_tables.py), not a straight line. The host holds ui_in for the window.
 *                 The counter clears when ui_in[7] rises (clk low), counts from the next rising edge of clk and stops
 *                 the moment ui_in[7] falls (clk low): N rising edges with ui_in[7] high count N - 0.5 clk periods.
 *                 Closing the window with the pins keeps the threshold valid for every counted event.
 *   ui_in[7:6] = 01  WRITE: register ui_in[5] follows ui_in[4:0] while clk is high (one latch per bit)
 *       reg 0  TAP[2:0], PATH[1:0]   TAP = sampling phase, one of 8 delay-line taps
 *                                    PATH[1] = link and oscillator on; PATH[0] = oscillator range:
 *                                    0 = ring of 5 stages (slow range), 1 = ring of 3 stages (fast range)
 *       reg 1  TRIM[2:0], SRC[1:0]   TRIM = oscillator current, 7 = fastest
 *                                    SRC 0 = bit errors, 2 = received ones, 3 = oscillator cycles
 *                                        (1 counts nothing). Some TRIM codes of the fast range do not
 *                                        oscillate: the oscillator count reads 0 there and the host skips them.
 *   ui_in[7:6] = 00  READ: ui_in[0] = 0: uo_out = count[7:0];  ui_in[0] = 1: uo_out = {zero, overflow, window, 5'b0}
 *   The count is in units of 16 events (the fast block divides its event stream by 16 before it leaves).
 *   zero = the count is 0 and has not overflowed: after an error window on a toggling stream this is the lock flag.
 *   The generator is held in its start state whenever no window is open and runs from the moment ui_in[7] rises, half
 *   a clk period before counting starts; the self-synchronising checker locks within a few tens of bits.
 *
 * State: 10 latches, 9 counter flip-flops, 1 window flip-flop.
 */

`default_nettype none

module tt_um_robutler_serdes (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire       clk,
    input  wire       rst_n
);

  wire run   = ui_in[7];
  wire write = ~ui_in[7] & ui_in[6];
  wire rsel  = ui_in[0];
  wire [5:0] thr = ui_in[5:0];

  // ---- configuration latches: transparent while clk is high in a write
  reg [4:0] r0, r1;
  always @* if (!rst_n) r0 = 5'd0; else if (clk && write && !ui_in[5]) r0 = ui_in[4:0];
  always @* if (!rst_n) r1 = 5'd0; else if (clk && write &&  ui_in[5]) r1 = ui_in[4:0];

  wire [2:0] tap  = r0[4:2];
  wire [1:0] path = r0[1:0];
  wire [2:0] trim = r1[4:2];
  wire [1:0] src  = r1[1:0];

  // ---- window: clear when ui_in[7] rises (clk is low then), count from the next rising edge until ui_in[7] falls
  reg run_q;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) run_q <= 1'b0; else run_q <= run;
  wire clr  = run & ~run_q;
  wire gate = run & run_q;
  wire seed = ~run;

  // ---- the fast block (custom layout; a behavioural model in simulation)
  wire evt;   // one rising edge per 16 selected events while gate is high
  serdes_fast u_fast (
      .thr(thr), .tap(tap), .seed(seed), .trim(trim),
      .path(path), .src(src), .gate(gate), .rst_n(rst_n), .evt(evt)
  );

  // ---- event counter: 8 bits and a sticky overflow, clocked by the event stream itself
  reg [7:0] cnt;
  reg       ovf;
  always @(posedge evt or posedge clr or negedge rst_n)
    if (!rst_n)   begin cnt <= 8'd0; ovf <= 1'b0; end
    else if (clr) begin cnt <= 8'd0; ovf <= 1'b0; end
    else begin
      cnt <= cnt + 8'd1;
      if (&cnt) ovf <= 1'b1;
    end

  wire zero = (cnt == 8'd0) & ~ovf;
  assign uo_out = rsel ? {zero, ovf, run_q, 5'b0} : cnt;

endmodule
