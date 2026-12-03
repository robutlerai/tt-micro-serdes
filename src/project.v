/*
 * Copyright (c) 2026 Robutler
 * SPDX-License-Identifier: Apache-2.0
 *
 * tt_um_robutler_serdes: PRBS-7 transmitter -> receiver loopback with an error counter and a lock flag.
 *
 * This revision is the digital shell of a serializer/deserializer test tile. The loopback here runs at the
 * clk rate (one bit every 1, 2, 4 or 8 clocks). A later revision of the same project replaces the channel
 * with an on-chip fast clock, a current-mode driver/receiver pair and a multilevel (PAM4) option, keeping
 * this pin map.
 *
 * The checker is self-synchronising: it predicts each received bit from the previous seven. One flipped
 * bit on the channel therefore counts as three errors (the bit itself and the two predictions it feeds).
 *
 * Pins (micro tile: clk, rst_n, ui_in, uo_out only):
 *   ui_in[0]   inject: a rising edge flips one transmitted bit
 *   ui_in[1]   clear the error counter (level)
 *   ui_in[2]   break the channel: the receiver sees a constant 1 (all-ones never satisfies the PRBS-7
 *              recurrence, so every bit counts as an error; all-zeros would)
 *   ui_in[4:3] bit period: 1, 2, 4 or 8 clocks
 *   uo_out[0]  transmitted bit (the serial stream)
 *   uo_out[1]  lock: 16 consecutive good bits since the last error
 *   uo_out[7:2] error count, saturating at 63
 */

`default_nettype none

module tt_um_robutler_serdes (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire       clk,
    input  wire       rst_n
);

  // Bit strobe: one bit every 2^ui_in[4:3] clocks
  reg  [2:0] div;
  wire [1:0] rate = ui_in[4:3];
  wire strobe = (rate == 2'd0) ? 1'b1 :
                (rate == 2'd1) ? (div[0]   == 1'b1) :
                (rate == 2'd2) ? (div[1:0] == 2'b11) :
                                 (div      == 3'b111);

  // Transmitter: PRBS-7, x^7 + x^6 + 1
  reg [6:0] tx;
  wire tx_bit = tx[6] ^ tx[5];

  // Error injection: a rising edge of ui_in[0] arms one flip on the next bit
  reg inj_q, inj_arm;
  wire inj_edge = ui_in[0] & ~inj_q;

  // Channel
  wire ch_bit = ui_in[2] ? 1'b1 : (tx_bit ^ inj_arm);

  // Receiver: self-synchronising PRBS-7 checker
  reg  [6:0] rx;
  wire       predicted = rx[6] ^ rx[5];
  wire       bit_err = ch_bit ^ predicted;
  reg  [2:0] fill;        // bits received since reset, up to 7
  wire       primed = (fill == 3'd7);
  reg  [4:0] good;        // consecutive good bits, saturating at 16
  reg  [5:0] errs;

  always @(posedge clk) begin
    if (!rst_n) begin
      div     <= 3'd0;
      tx      <= 7'h7F;
      inj_q   <= 1'b0;
      inj_arm <= 1'b0;
      rx      <= 7'd0;
      fill    <= 3'd0;
      good    <= 5'd0;
      errs    <= 6'd0;
    end else begin
      div   <= div + 3'd1;
      inj_q <= ui_in[0];
      // An edge on a strobe cycle arms the next bit; a strobe consumes the armed flip
      inj_arm <= inj_edge | (inj_arm & ~strobe);

      if (strobe) begin
        tx      <= {tx[5:0], tx_bit};
        rx      <= {rx[5:0], ch_bit};
        if (!primed) fill <= fill + 3'd1;
        if (primed && bit_err) begin
          good <= 5'd0;
          if (errs != 6'd63) errs <= errs + 6'd1;
        end else if (primed && good != 5'd16) begin
          good <= good + 5'd1;
        end
      end

      if (ui_in[1]) errs <= 6'd0;
    end
  end

  assign uo_out = {errs, (good == 5'd16), tx_bit};

endmodule
