/*
 * Copyright (c) 2026 Robutler
 * SPDX-License-Identifier: Apache-2.0
 *
 * tileGvw1_ANA: SIMULATION MODEL of the custom block as the gate-level netlist instantiates it (gl/tt_um_robutler_serdes.v),
 * under the layout's own cell name.
 * On silicon this block is transistor-level layout. Here its pins are mapped onto the behavioural model src/serdes_fast.v:
 * the one-hot ring selects S3 / S5 back to PATH, the one-hot event selects SE / SO / SC back to SRC and the window.
 * The block has no reset pin; the model starts its state once at time zero. ENB high switches the block's supply off
 * (the standard-cell block drives it from reset and register 0 bit 1); the model then sends no events.
 */
`default_nettype none
`timescale 1ps / 1ps

module tileGvw1_ANA (
    inout  wire VDD,
    inout  wire VSS,
    input  wire D0, D1, D2, D3, D4, D5,   // threshold ladder code
    input  wire TAP0, TAP1, TAP2,         // sampling phase
    input  wire TRIM0, TRIM1, TRIM2,      // oscillator current
    input  wire S3, S5,                   // ring of 3 or of 5 stages (both low: stopped)
    input  wire SE, SO, SC,               // counted events: bit errors, received ones, oscillator cycles
    input  wire SEED,                     // 1 holds the generator in its start state
    input  wire ENB,                      // 1 = supply switched off
    output wire EVT                       // one rising edge per 16 selected events
);
  reg por;
  initial begin por = 1'b0; #1000 por = 1'b1; end
  wire [1:0] path = {S3 | S5, S3};
  wire [1:0] src  = SO ? 2'd2 : SC ? 2'd3 : SE ? 2'd0 : 2'd1;
  wire evt_on;
  serdes_fast u_model (
      .thr({D5, D4, D3, D2, D1, D0}), .tap({TAP2, TAP1, TAP0}), .seed(SEED), .trim({TRIM2, TRIM1, TRIM0}),
      .path(path), .src(src), .gate(SE | SO | SC), .rst_n(por), .evt(evt_on)
  );
  assign EVT = evt_on & ~ENB;
endmodule
