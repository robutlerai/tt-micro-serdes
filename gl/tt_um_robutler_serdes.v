// tt_um_robutler_serdes: gate-level netlist of the tile.
// u_dig is the standard-cell block (placed and routed by REDA; its netlist below is REDA's, from the routed layout).
// u_ana is the custom block (oscillator, PRBS-7 generator and checker, driver, channel, slicer, delay line, threshold
// ladder, event select, divide-by-16): transistor-level layout on a switched supply (ENB high = off), a black box here;
// test/serdes_analog_model.v models it.
module tt_um_robutler_serdes (VPWR,
    VGND,
    clk,
    rst_n,
    ui_in,
    uo_out);
 inout VPWR;
 inout VGND;
 input clk;
 input rst_n;
 input [7:0] ui_in;
 output [7:0] uo_out;

 wire [2:0] tap;
 wire [2:0] trim;
 wire s3, s5, se, so, sc, seed, evt, enb;

 serdes_slow12 u_dig (
    .clk(clk),
    .rst_n(rst_n),
    .\ui_in[0] (ui_in[0]),
    .\ui_in[1] (ui_in[1]),
    .\ui_in[2] (ui_in[2]),
    .\ui_in[3] (ui_in[3]),
    .\ui_in[4] (ui_in[4]),
    .\ui_in[5] (ui_in[5]),
    .\ui_in[6] (ui_in[6]),
    .\ui_in[7] (ui_in[7]),
    .\uo_out[0] (uo_out[0]),
    .\uo_out[1] (uo_out[1]),
    .\uo_out[2] (uo_out[2]),
    .\uo_out[3] (uo_out[3]),
    .\uo_out[4] (uo_out[4]),
    .\uo_out[5] (uo_out[5]),
    .\uo_out[6] (uo_out[6]),
    .\uo_out[7] (uo_out[7]),
    .so(so),
    .sc(sc),
    .se(se),
    .seed(seed),
    .s3(s3),
    .s5(s5),
    .\tap[1] (tap[1]),
    .\tap[2] (tap[2]),
    .\tap[0] (tap[0]),
    .\trim[0] (trim[0]),
    .\trim[2] (trim[2]),
    .\trim[1] (trim[1]),
    .enb(enb),
    .evt(evt));
 serdes_analog u_ana (
    .VDD(VPWR),
    .VSS(VGND),
    .D0(ui_in[0]),
    .D1(ui_in[1]),
    .D2(ui_in[2]),
    .D3(ui_in[3]),
    .D4(ui_in[4]),
    .D5(ui_in[5]),
    .TAP0(tap[0]),
    .TAP1(tap[1]),
    .TAP2(tap[2]),
    .TRIM0(trim[0]),
    .TRIM1(trim[1]),
    .TRIM2(trim[2]),
    .S3(s3),
    .S5(s5),
    .SE(se),
    .SO(so),
    .SC(sc),
    .SEED(seed),
    .EVT(evt),
    .ENB(enb));
endmodule

`ifndef SIM
(* blackbox *)
module serdes_analog (VDD, VSS, D0, D1, D2, D3, D4, D5, TAP0, TAP1, TAP2, TRIM0, TRIM1, TRIM2, S3, S5, SE, SO, SC, SEED, EVT, ENB);
 inout VDD;
 inout VSS;
 input D0;
 input D1;
 input D2;
 input D3;
 input D4;
 input D5;
 input TAP0;
 input TAP1;
 input TAP2;
 input TRIM0;
 input TRIM1;
 input TRIM2;
 input S3;
 input S5;
 input SE;
 input SO;
 input SC;
 input SEED;
 output EVT;
 input ENB;
endmodule
`endif

module serdes_slow12 (clk,
    rst_n,
    \ui_in[0] ,
    \ui_in[1] ,
    \ui_in[2] ,
    \ui_in[3] ,
    \ui_in[4] ,
    \ui_in[5] ,
    \ui_in[6] ,
    \ui_in[7] ,
    \uo_out[0] ,
    \uo_out[1] ,
    \uo_out[2] ,
    \uo_out[3] ,
    \uo_out[4] ,
    \uo_out[5] ,
    \uo_out[6] ,
    \uo_out[7] ,
    so,
    sc,
    se,
    seed,
    s3,
    s5,
    \tap[1] ,
    \tap[2] ,
    \tap[0] ,
    \trim[0] ,
    \trim[2] ,
    \trim[1] ,
    enb,
    evt);
 input clk;
 input rst_n;
 input \ui_in[0] ;
 input \ui_in[1] ;
 input \ui_in[2] ;
 input \ui_in[3] ;
 input \ui_in[4] ;
 input \ui_in[5] ;
 input \ui_in[6] ;
 input \ui_in[7] ;
 output \uo_out[0] ;
 output \uo_out[1] ;
 output \uo_out[2] ;
 output \uo_out[3] ;
 output \uo_out[4] ;
 output \uo_out[5] ;
 output \uo_out[6] ;
 output \uo_out[7] ;
 output so;
 output sc;
 output se;
 output seed;
 output s3;
 output s5;
 output \tap[1] ;
 output \tap[2] ;
 output \tap[0] ;
 output \trim[0] ;
 output \trim[2] ;
 output \trim[1] ;
 output enb;
 input evt;
 wire \cnt[7] ;
 wire \cnt[6] ;
 wire \cnt[5] ;
 wire \cnt[4] ;
 wire \cnt[3] ;
 wire \cnt[2] ;
 wire \cnt[1] ;
 wire \cnt[0] ;
 wire en;
 wire evti;
 wire gate;
 wire path0;
 wire path1;
 wire src0;
 wire src1;
 wire p0n;
 wire s0n;
 wire s1n;
 wire a5n;
 wire c2;
 wire c3;
 wire c4;
 wire c5;
 wire c6;
 wire c7;
 wire c8;
 wire clr;
 wire clrn;
 wire crn;
 wire d0;
 wire d1;
 wire d2;
 wire d3;
 wire d4;
 wire d5;
 wire d6;
 wire d7;
 wire dov;
 wire en0;
 wire en1;
 wire lo;
 wire ovf;
 wire ovfn;
 wire run_q;
 wire run_qn;
 wire wr;
 wire z0;
 wire z1;
 wire zero;
 gf180mcu_fd_sc_mcu7t5v0__inv_1 u1 (.I(\ui_in[7] ),
    .ZN(seed));
 gf180mcu_fd_sc_mcu7t5v0__inv_1 u2 (.I(\ui_in[5] ),
    .ZN(a5n));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 u3 (.A2(\ui_in[6] ),
    .A1(seed),
    .Z(wr));
 gf180mcu_fd_sc_mcu7t5v0__and3_1 u4 (.A1(clk),
    .A3(a5n),
    .Z(en0),
    .A2(wr));
 gf180mcu_fd_sc_mcu7t5v0__and3_1 u5 (.A3(\ui_in[5] ),
    .A1(clk),
    .Z(en1),
    .A2(wr));
 gf180mcu_fd_sc_mcu7t5v0__latrnq_1 u6 (.D(\ui_in[0] ),
    .RN(rst_n),
    .Q(path0),
    .E(en0));
 gf180mcu_fd_sc_mcu7t5v0__latrnq_1 u7 (.D(\ui_in[1] ),
    .RN(rst_n),
    .Q(path1),
    .E(en0));
 gf180mcu_fd_sc_mcu7t5v0__latrnq_1 u8 (.D(\ui_in[2] ),
    .RN(rst_n),
    .Q(\tap[0] ),
    .E(en0));
 gf180mcu_fd_sc_mcu7t5v0__latrnq_1 u9 (.D(\ui_in[3] ),
    .RN(rst_n),
    .Q(\tap[1] ),
    .E(en0));
 gf180mcu_fd_sc_mcu7t5v0__latrnq_1 u10 (.D(\ui_in[4] ),
    .RN(rst_n),
    .Q(\tap[2] ),
    .E(en0));
 gf180mcu_fd_sc_mcu7t5v0__latrnq_1 u11 (.D(\ui_in[0] ),
    .RN(rst_n),
    .Q(src0),
    .E(en1));
 gf180mcu_fd_sc_mcu7t5v0__latrnq_1 u12 (.D(\ui_in[1] ),
    .RN(rst_n),
    .Q(src1),
    .E(en1));
 gf180mcu_fd_sc_mcu7t5v0__latrnq_1 u13 (.D(\ui_in[2] ),
    .RN(rst_n),
    .Q(\trim[0] ),
    .E(en1));
 gf180mcu_fd_sc_mcu7t5v0__latrnq_1 u14 (.D(\ui_in[3] ),
    .RN(rst_n),
    .Q(\trim[1] ),
    .E(en1));
 gf180mcu_fd_sc_mcu7t5v0__latrnq_1 u15 (.D(\ui_in[4] ),
    .RN(rst_n),
    .Q(\trim[2] ),
    .E(en1));
 gf180mcu_fd_sc_mcu7t5v0__dffrnq_1 u16 (.D(\ui_in[7] ),
    .CLK(clk),
    .RN(rst_n),
    .Q(run_q));
 gf180mcu_fd_sc_mcu7t5v0__inv_1 u17 (.I(run_q),
    .ZN(run_qn));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 u18 (.A1(\ui_in[7] ),
    .Z(clr),
    .A2(run_qn));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 u19 (.A1(\ui_in[7] ),
    .Z(gate),
    .A2(run_q));
 gf180mcu_fd_sc_mcu7t5v0__inv_1 u20 (.I(clr),
    .ZN(clrn));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 u21 (.A1(rst_n),
    .A2(clrn),
    .Z(crn));
 gf180mcu_fd_sc_mcu7t5v0__inv_1 u22 (.I(\cnt[0] ),
    .ZN(d0));
 gf180mcu_fd_sc_mcu7t5v0__dffrnq_1 u23 (.Q(\cnt[0] ),
    .CLK(evti),
    .RN(crn),
    .D(d0));
 gf180mcu_fd_sc_mcu7t5v0__xor2_1 u24 (.A1(\cnt[1] ),
    .A2(\cnt[0] ),
    .Z(d1));
 gf180mcu_fd_sc_mcu7t5v0__dffrnq_1 u25 (.Q(\cnt[1] ),
    .CLK(evti),
    .RN(crn),
    .D(d1));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 u26 (.A1(\cnt[1] ),
    .A2(\cnt[0] ),
    .Z(c2));
 gf180mcu_fd_sc_mcu7t5v0__xor2_1 u27 (.A1(\cnt[2] ),
    .A2(c2),
    .Z(d2));
 gf180mcu_fd_sc_mcu7t5v0__dffrnq_1 u28 (.Q(\cnt[2] ),
    .CLK(evti),
    .RN(crn),
    .D(d2));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 u29 (.A1(\cnt[2] ),
    .A2(c2),
    .Z(c3));
 gf180mcu_fd_sc_mcu7t5v0__xor2_1 u30 (.A1(\cnt[3] ),
    .A2(c3),
    .Z(d3));
 gf180mcu_fd_sc_mcu7t5v0__dffrnq_1 u31 (.Q(\cnt[3] ),
    .CLK(evti),
    .RN(crn),
    .D(d3));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 u32 (.A1(\cnt[3] ),
    .A2(c3),
    .Z(c4));
 gf180mcu_fd_sc_mcu7t5v0__xor2_1 u33 (.A1(\cnt[4] ),
    .A2(c4),
    .Z(d4));
 gf180mcu_fd_sc_mcu7t5v0__dffrnq_1 u34 (.Q(\cnt[4] ),
    .CLK(evti),
    .RN(crn),
    .D(d4));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 u35 (.A1(\cnt[4] ),
    .A2(c4),
    .Z(c5));
 gf180mcu_fd_sc_mcu7t5v0__xor2_1 u36 (.A1(\cnt[5] ),
    .A2(c5),
    .Z(d5));
 gf180mcu_fd_sc_mcu7t5v0__dffrnq_1 u37 (.Q(\cnt[5] ),
    .CLK(evti),
    .RN(crn),
    .D(d5));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 u38 (.A1(\cnt[5] ),
    .A2(c5),
    .Z(c6));
 gf180mcu_fd_sc_mcu7t5v0__xor2_1 u39 (.A1(\cnt[6] ),
    .A2(c6),
    .Z(d6));
 gf180mcu_fd_sc_mcu7t5v0__dffrnq_1 u40 (.Q(\cnt[6] ),
    .CLK(evti),
    .RN(crn),
    .D(d6));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 u41 (.A1(\cnt[6] ),
    .A2(c6),
    .Z(c7));
 gf180mcu_fd_sc_mcu7t5v0__xor2_1 u42 (.A1(\cnt[7] ),
    .A2(c7),
    .Z(d7));
 gf180mcu_fd_sc_mcu7t5v0__dffrnq_1 u43 (.Q(\cnt[7] ),
    .CLK(evti),
    .RN(crn),
    .D(d7));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 u44 (.A1(\cnt[7] ),
    .A2(c7),
    .Z(c8));
 gf180mcu_fd_sc_mcu7t5v0__or2_1 u45 (.A2(c8),
    .Z(dov),
    .A1(ovf));
 gf180mcu_fd_sc_mcu7t5v0__dffrnq_1 u46 (.CLK(evti),
    .RN(crn),
    .D(dov),
    .Q(ovf));
 gf180mcu_fd_sc_mcu7t5v0__nor4_1 u47 (.A4(\cnt[3] ),
    .A3(\cnt[2] ),
    .A2(\cnt[1] ),
    .A1(\cnt[0] ),
    .ZN(z0));
 gf180mcu_fd_sc_mcu7t5v0__nor4_1 u48 (.A4(\cnt[7] ),
    .A3(\cnt[6] ),
    .A2(\cnt[5] ),
    .A1(\cnt[4] ),
    .ZN(z1));
 gf180mcu_fd_sc_mcu7t5v0__inv_1 u49 (.I(ovf),
    .ZN(ovfn));
 gf180mcu_fd_sc_mcu7t5v0__and3_1 u50 (.A3(ovfn),
    .A1(z0),
    .A2(z1),
    .Z(zero));
 gf180mcu_fd_sc_mcu7t5v0__tiel u51 (.ZN(lo));
 gf180mcu_fd_sc_mcu7t5v0__mux2_1 u52 (.S(\ui_in[0] ),
    .Z(\uo_out[0] ),
    .I0(\cnt[0] ),
    .I1(lo));
 gf180mcu_fd_sc_mcu7t5v0__mux2_1 u53 (.S(\ui_in[0] ),
    .Z(\uo_out[1] ),
    .I0(\cnt[1] ),
    .I1(lo));
 gf180mcu_fd_sc_mcu7t5v0__mux2_1 u54 (.S(\ui_in[0] ),
    .Z(\uo_out[2] ),
    .I0(\cnt[2] ),
    .I1(lo));
 gf180mcu_fd_sc_mcu7t5v0__mux2_1 u55 (.S(\ui_in[0] ),
    .Z(\uo_out[3] ),
    .I0(\cnt[3] ),
    .I1(lo));
 gf180mcu_fd_sc_mcu7t5v0__mux2_1 u56 (.S(\ui_in[0] ),
    .Z(\uo_out[4] ),
    .I0(\cnt[4] ),
    .I1(lo));
 gf180mcu_fd_sc_mcu7t5v0__mux2_1 u57 (.S(\ui_in[0] ),
    .Z(\uo_out[5] ),
    .I0(\cnt[5] ),
    .I1(run_q));
 gf180mcu_fd_sc_mcu7t5v0__mux2_1 u58 (.S(\ui_in[0] ),
    .Z(\uo_out[6] ),
    .I0(\cnt[6] ),
    .I1(ovf));
 gf180mcu_fd_sc_mcu7t5v0__mux2_1 u59 (.S(\ui_in[0] ),
    .Z(\uo_out[7] ),
    .I0(\cnt[7] ),
    .I1(zero));
 gf180mcu_fd_sc_mcu7t5v0__inv_1 u60 (.I(path0),
    .ZN(p0n));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 u61 (.Z(s5),
    .A1(en),
    .A2(p0n));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 u62 (.Z(s3),
    .A1(en),
    .A2(path0));
 gf180mcu_fd_sc_mcu7t5v0__inv_1 u63 (.I(src0),
    .ZN(s0n));
 gf180mcu_fd_sc_mcu7t5v0__inv_1 u64 (.I(src1),
    .ZN(s1n));
 gf180mcu_fd_sc_mcu7t5v0__and3_1 u65 (.Z(se),
    .A1(gate),
    .A3(s0n),
    .A2(s1n));
 gf180mcu_fd_sc_mcu7t5v0__and3_1 u66 (.Z(so),
    .A1(gate),
    .A2(src1),
    .A3(s0n));
 gf180mcu_fd_sc_mcu7t5v0__and3_1 u67 (.Z(sc),
    .A1(gate),
    .A3(src0),
    .A2(src1));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 g1 (.A2(rst_n),
    .Z(en),
    .A1(path1));
 gf180mcu_fd_sc_mcu7t5v0__inv_1 g2 (.ZN(enb),
    .I(en));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 g4 (.A1(evt),
    .A2(en),
    .Z(evti));
endmodule
