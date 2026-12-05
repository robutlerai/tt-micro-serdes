/*
 * Copyright (c) 2026 Robutler
 * SPDX-License-Identifier: Apache-2.0
 *
 * serdes_fast: BEHAVIOURAL MODEL of the fast block, for simulation and for the digital twin. On silicon this block
 * is custom layout (ring oscillator with a 3 or 5 stage range, TSPC PRBS-7 generator and checker, current-mode driver,
 * on-chip channel, clocked slicer with a threshold pair, delay line, threshold ladder, event select, divide-by-16).
 * The tables and numbers below are transistor-level simulations of the extracted layout at tt, 25 C, 3.3 V (the
 * threshold table is the schematic-level simulation of the slicer); host/twin_tables.py holds the same tables for the slow
 * and fast corners.
 *
 * What is modelled: the oscillator frequency against RANGE and TRIM (codes that do not oscillate give no clock); the
 * PRBS-7 stream; the channel as a single-pole settling waveform with the driver's swing; the slicer as a threshold
 * (the simulated threshold of each ladder code) with offset and noise at the sampling instant set by TAP, with clock
 * jitter; the rate above which the link stops working; the self-synchronising checker; the event selection and the
 * divide-by-16.
 */
`default_nettype none
`timescale 1ps / 1ps

module serdes_fast #(
    parameter real SWING_V    = 0.442,     // settled differential level at the slicer (plus and minus)
    parameter real TAU_PS     = 113.3,    // settling time constant at the slicer
    parameter real NOISE_V    = 0.008,    // slicer noise, one sigma
    parameter real OFFSET_V   = 0.0,      // slicer offset
    parameter real JITTER_PS  = 34.0,     // sampling instant against the data edge, one sigma (the data edge moves with the pattern)
    parameter real UI_MIN_PS  = 588.2     // 1.70 Gb/s: the model's link limit, above every rate the oscillator sets
) (
    input  wire [5:0] thr,     // ladder code of the slicer threshold
    input  wire [2:0] tap,     // sampling phase: delay-line tap
    input  wire       seed,    // 1 holds the generator in its start state
    input  wire [2:0] trim,    // oscillator current
    input  wire [1:0] path,    // path[1] = link and oscillator on, path[0] = ring range (0: 5 stages, 1: 3 stages)
    input  wire [1:0] src,     // counted events: 0 bit errors, 2 received ones, 3 oscillator cycles (1: none)
    input  wire       gate,    // window
    input  wire       rst_n,
    output reg        evt      // one rising edge per 16 selected events while gate is high
);
  // ---- oscillator: GHz against TRIM, ring closed over 5 or 3 stages; 0 = that code does not oscillate
  function real f_ghz(input rng, input [2:0] t);
    begin
      f_ghz = 0.0;
      if (!rng) case (t)
        0: f_ghz = 0.270;
        1: f_ghz = 0.432;
        2: f_ghz = 0.530;
        3: f_ghz = 0.595;
        4: f_ghz = 0.636;
        5: f_ghz = 0.664;
        6: f_ghz = 0.683;
        7: f_ghz = 0.698;
      endcase else case (t)
        0: f_ghz = 0.000;
        1: f_ghz = 0.713;
        2: f_ghz = 0.829;
        3: f_ghz = 0.911;
        4: f_ghz = 0.966;
        5: f_ghz = 1.005;
        6: f_ghz = 1.033;
        7: f_ghz = 1.055;
      endcase
    end
  endfunction
  // ---- sampling instant of each delay-line tap after the data edge at the slicer, ps (post-layout: the taps are not evenly spaced)
  function real tapx_ps(input [2:0] t);
    begin
      tapx_ps = 0.0;
      case (t)
        0: tapx_ps = 264.0;
        1: tapx_ps = 405.0;
        2: tapx_ps = 572.0;
        3: tapx_ps = 714.0;
        4: tapx_ps = 948.0;
        5: tapx_ps = 1087.0;
        6: tapx_ps = 1223.0;
        7: tapx_ps = 1324.0;
      endcase
    end
  endfunction
  // ---- slicer threshold in mV for each ladder code (differential, at the slicer input)
  function real thr_mv(input [5:0] c);
    begin
      thr_mv = 0.0;
      case (c)
        0: thr_mv = -812.0;
        1: thr_mv = -812.0;
        2: thr_mv = -812.0;
        3: thr_mv = -812.0;
        4: thr_mv = -812.0;
        5: thr_mv = -812.0;
        6: thr_mv = -812.0;
        7: thr_mv = -812.0;
        8: thr_mv = -812.0;
        9: thr_mv = -812.0;
        10: thr_mv = -812.0;
        11: thr_mv = -812.0;
        12: thr_mv = -812.0;
        13: thr_mv = -812.0;
        14: thr_mv = -812.0;
        15: thr_mv = -812.0;
        16: thr_mv = -808.0;
        17: thr_mv = -802.0;
        18: thr_mv = -792.0;
        19: thr_mv = -782.0;
        20: thr_mv = -762.0;
        21: thr_mv = -742.0;
        22: thr_mv = -718.0;
        23: thr_mv = -692.0;
        24: thr_mv = -662.0;
        25: thr_mv = -632.0;
        26: thr_mv = -602.0;
        27: thr_mv = -568.0;
        28: thr_mv = -532.0;
        29: thr_mv = -492.0;
        30: thr_mv = -458.0;
        31: thr_mv = -418.0;
        32: thr_mv = -378.0;
        33: thr_mv = -332.0;
        34: thr_mv = -292.0;
        35: thr_mv = -248.0;
        36: thr_mv = -208.0;
        37: thr_mv = -162.0;
        38: thr_mv = -118.0;
        39: thr_mv = -78.0;
        40: thr_mv = -32.0;
        41: thr_mv = 12.0;
        42: thr_mv = 52.0;
        43: thr_mv = 98.0;
        44: thr_mv = 138.0;
        45: thr_mv = 182.0;
        46: thr_mv = 222.0;
        47: thr_mv = 268.0;
        48: thr_mv = 308.0;
        49: thr_mv = 352.0;
        50: thr_mv = 392.0;
        51: thr_mv = 432.0;
        52: thr_mv = 478.0;
        53: thr_mv = 518.0;
        54: thr_mv = 558.0;
        55: thr_mv = 598.0;
        56: thr_mv = 638.0;
        57: thr_mv = 678.0;
        58: thr_mv = 718.0;
        59: thr_mv = 752.0;
        60: thr_mv = 792.0;
        61: thr_mv = 828.0;
        62: thr_mv = 868.0;
        63: thr_mv = 908.0;
      endcase
    end
  endfunction

  real f_hz, ui_ps;
  always @* begin
    f_hz  = path[1] ? 1.0e9 * f_ghz(path[0], trim) : 0.0;
    ui_ps = (f_hz > 0.0) ? 1.0e12 / f_hz : 0.0;
  end
  reg ck;
  initial begin ck = 1'b0; evt = 1'b0; end
  always begin
    if (ui_ps > 0.0) begin #(ui_ps / 2.0) ck = 1'b1; #(ui_ps / 2.0) ck = 1'b0; end
    else #1000 ck = 1'b0;
  end

  // ---- generator: PRBS-7, x^7 + x^6 + 1
  reg [6:0] g;
  // ---- channel and slicer, evaluated once per bit at the sampling instant
  real v_start, v_end, target, x_ps, v_s, noise, jit;
  reg [31:0] lfsr2;
  reg [31:0] lfsr;
  reg [6:0] r;          // checker register
  reg pp, rx, err;
  reg [3:0] div;
  wire sel = (src == 2'd0) ? err : (src == 2'd2) ? r[0] : (src == 2'd3);

  always @(posedge ck or negedge rst_n) begin
    if (!rst_n) begin
      g <= 7'h7f; r <= 7'd0; pp <= 1'b0; err <= 1'b0; div <= 4'd0; evt <= 1'b0;
      lfsr <= 32'h1badf00d; lfsr2 <= 32'h2c0ffee1; v_end = 0.0;
    end else begin
      g <= seed ? 7'h7f : {g[5:0], g[6] ^ g[5]};
      // noise: sum of four uniform values, scaled to one sigma
      lfsr <= {lfsr[30:0], lfsr[31] ^ lfsr[21] ^ lfsr[1] ^ lfsr[0]};
      noise = NOISE_V * (($itor(lfsr[7:0]) + $itor(lfsr[15:8]) + $itor(lfsr[23:16]) + $itor(lfsr[31:24])) / 255.0 - 2.0) * 1.732;
      lfsr2 <= {lfsr2[30:0], lfsr2[31] ^ lfsr2[21] ^ lfsr2[1] ^ lfsr2[0]} ^ {24'd0, lfsr[7:0]};
      jit = JITTER_PS * (($itor(lfsr2[7:0]) + $itor(lfsr2[15:8]) + $itor(lfsr2[23:16]) + $itor(lfsr2[31:24])) / 255.0 - 2.0) * 1.732;
      // settling waveform of this bit and its value at the sampling instant
      target  = g[0] ? SWING_V : -SWING_V;
      v_start = v_end;
      x_ps    = tapx_ps(tap) + jit;
      x_ps    = x_ps - ui_ps * $floor(x_ps / ui_ps);          // position inside the bit
      v_s     = target + (v_start - target) * $exp(-x_ps / TAU_PS) + noise + OFFSET_V;
      v_end   = target + (v_start - target) * $exp(-ui_ps / TAU_PS);
      rx      = (ui_ps < UI_MIN_PS) ? lfsr[3] : (v_s > thr_mv(thr) / 1000.0);
      // self-synchronising checker, pipelined as in the circuit
      r   <= {r[5:0], rx};
      pp  <= r[5] ^ r[6];
      err <= r[0] ^ pp;
      // event selection and divide-by-16
      if (gate && sel) begin
        div <= div + 4'd1;
        if (div == 4'd15) evt <= 1'b1;
        if (div == 4'd7)  evt <= 1'b0;
      end
    end
  end
endmodule
