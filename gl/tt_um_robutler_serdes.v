// tt_um_robutler_serdes: gate-level netlist of the tile, one module with every cell powered (VDD/VNW on VPWR, VSS/VPW on VGND).
// The standard cells are the tile's digital block, placed and routed by REDA (gf180mcu_fd_sc_mcu7t5v0).
// u_ana is the custom block (oscillator, PRBS-7 generator and checker, driver, channel, slicer, delay line, threshold
// ladder, event select, divide-by-16): transistor-level layout on a switched supply (ENB high = off). It is a black box
// here, named as the layout names it (GDS cell tileGvw1_ANA, same pin labels); test/serdes_analog_model.v models it.
// u_cd0/u_cd1 are the two MOS decoupling capacitors placed in the top cell (GDS cells tileGvw1_CD0/CD1).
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

 // the standard-cell block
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
 gf180mcu_fd_sc_mcu7t5v0__inv_1 u1 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .I(ui_in[7]),
    .ZN(seed));
 gf180mcu_fd_sc_mcu7t5v0__inv_1 u2 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .I(ui_in[5]),
    .ZN(a5n));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 u3 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .A2(ui_in[6]),
    .A1(seed),
    .Z(wr));
 gf180mcu_fd_sc_mcu7t5v0__and3_1 u4 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .A1(clk),
    .A3(a5n),
    .Z(en0),
    .A2(wr));
 gf180mcu_fd_sc_mcu7t5v0__and3_1 u5 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .A3(ui_in[5]),
    .A1(clk),
    .Z(en1),
    .A2(wr));
 gf180mcu_fd_sc_mcu7t5v0__latrnq_1 u6 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .D(ui_in[0]),
    .RN(rst_n),
    .Q(path0),
    .E(en0));
 gf180mcu_fd_sc_mcu7t5v0__latrnq_1 u7 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .D(ui_in[1]),
    .RN(rst_n),
    .Q(path1),
    .E(en0));
 gf180mcu_fd_sc_mcu7t5v0__latrnq_1 u8 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .D(ui_in[2]),
    .RN(rst_n),
    .Q(tap[0]),
    .E(en0));
 gf180mcu_fd_sc_mcu7t5v0__latrnq_1 u9 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .D(ui_in[3]),
    .RN(rst_n),
    .Q(tap[1]),
    .E(en0));
 gf180mcu_fd_sc_mcu7t5v0__latrnq_1 u10 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .D(ui_in[4]),
    .RN(rst_n),
    .Q(tap[2]),
    .E(en0));
 gf180mcu_fd_sc_mcu7t5v0__latrnq_1 u11 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .D(ui_in[0]),
    .RN(rst_n),
    .Q(src0),
    .E(en1));
 gf180mcu_fd_sc_mcu7t5v0__latrnq_1 u12 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .D(ui_in[1]),
    .RN(rst_n),
    .Q(src1),
    .E(en1));
 gf180mcu_fd_sc_mcu7t5v0__latrnq_1 u13 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .D(ui_in[2]),
    .RN(rst_n),
    .Q(trim[0]),
    .E(en1));
 gf180mcu_fd_sc_mcu7t5v0__latrnq_1 u14 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .D(ui_in[3]),
    .RN(rst_n),
    .Q(trim[1]),
    .E(en1));
 gf180mcu_fd_sc_mcu7t5v0__latrnq_1 u15 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .D(ui_in[4]),
    .RN(rst_n),
    .Q(trim[2]),
    .E(en1));
 gf180mcu_fd_sc_mcu7t5v0__dffrnq_1 u16 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .D(ui_in[7]),
    .CLK(clk),
    .RN(rst_n),
    .Q(run_q));
 gf180mcu_fd_sc_mcu7t5v0__inv_1 u17 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .I(run_q),
    .ZN(run_qn));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 u18 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .A1(ui_in[7]),
    .Z(clr),
    .A2(run_qn));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 u19 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .A1(ui_in[7]),
    .Z(gate),
    .A2(run_q));
 gf180mcu_fd_sc_mcu7t5v0__inv_1 u20 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .I(clr),
    .ZN(clrn));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 u21 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .A1(rst_n),
    .A2(clrn),
    .Z(crn));
 gf180mcu_fd_sc_mcu7t5v0__inv_1 u22 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .I(\cnt[0] ),
    .ZN(d0));
 gf180mcu_fd_sc_mcu7t5v0__dffrnq_1 u23 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .Q(\cnt[0] ),
    .CLK(evti),
    .RN(crn),
    .D(d0));
 gf180mcu_fd_sc_mcu7t5v0__xor2_1 u24 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .A1(\cnt[1] ),
    .A2(\cnt[0] ),
    .Z(d1));
 gf180mcu_fd_sc_mcu7t5v0__dffrnq_1 u25 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .Q(\cnt[1] ),
    .CLK(evti),
    .RN(crn),
    .D(d1));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 u26 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .A1(\cnt[1] ),
    .A2(\cnt[0] ),
    .Z(c2));
 gf180mcu_fd_sc_mcu7t5v0__xor2_1 u27 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .A1(\cnt[2] ),
    .A2(c2),
    .Z(d2));
 gf180mcu_fd_sc_mcu7t5v0__dffrnq_1 u28 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .Q(\cnt[2] ),
    .CLK(evti),
    .RN(crn),
    .D(d2));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 u29 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .A1(\cnt[2] ),
    .A2(c2),
    .Z(c3));
 gf180mcu_fd_sc_mcu7t5v0__xor2_1 u30 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .A1(\cnt[3] ),
    .A2(c3),
    .Z(d3));
 gf180mcu_fd_sc_mcu7t5v0__dffrnq_1 u31 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .Q(\cnt[3] ),
    .CLK(evti),
    .RN(crn),
    .D(d3));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 u32 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .A1(\cnt[3] ),
    .A2(c3),
    .Z(c4));
 gf180mcu_fd_sc_mcu7t5v0__xor2_1 u33 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .A1(\cnt[4] ),
    .A2(c4),
    .Z(d4));
 gf180mcu_fd_sc_mcu7t5v0__dffrnq_1 u34 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .Q(\cnt[4] ),
    .CLK(evti),
    .RN(crn),
    .D(d4));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 u35 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .A1(\cnt[4] ),
    .A2(c4),
    .Z(c5));
 gf180mcu_fd_sc_mcu7t5v0__xor2_1 u36 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .A1(\cnt[5] ),
    .A2(c5),
    .Z(d5));
 gf180mcu_fd_sc_mcu7t5v0__dffrnq_1 u37 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .Q(\cnt[5] ),
    .CLK(evti),
    .RN(crn),
    .D(d5));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 u38 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .A1(\cnt[5] ),
    .A2(c5),
    .Z(c6));
 gf180mcu_fd_sc_mcu7t5v0__xor2_1 u39 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .A1(\cnt[6] ),
    .A2(c6),
    .Z(d6));
 gf180mcu_fd_sc_mcu7t5v0__dffrnq_1 u40 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .Q(\cnt[6] ),
    .CLK(evti),
    .RN(crn),
    .D(d6));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 u41 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .A1(\cnt[6] ),
    .A2(c6),
    .Z(c7));
 gf180mcu_fd_sc_mcu7t5v0__xor2_1 u42 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .A1(\cnt[7] ),
    .A2(c7),
    .Z(d7));
 gf180mcu_fd_sc_mcu7t5v0__dffrnq_1 u43 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .Q(\cnt[7] ),
    .CLK(evti),
    .RN(crn),
    .D(d7));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 u44 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .A1(\cnt[7] ),
    .A2(c7),
    .Z(c8));
 gf180mcu_fd_sc_mcu7t5v0__or2_1 u45 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .A2(c8),
    .Z(dov),
    .A1(ovf));
 gf180mcu_fd_sc_mcu7t5v0__dffrnq_1 u46 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .CLK(evti),
    .RN(crn),
    .D(dov),
    .Q(ovf));
 gf180mcu_fd_sc_mcu7t5v0__nor4_1 u47 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .A4(\cnt[3] ),
    .A3(\cnt[2] ),
    .A2(\cnt[1] ),
    .A1(\cnt[0] ),
    .ZN(z0));
 gf180mcu_fd_sc_mcu7t5v0__nor4_1 u48 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .A4(\cnt[7] ),
    .A3(\cnt[6] ),
    .A2(\cnt[5] ),
    .A1(\cnt[4] ),
    .ZN(z1));
 gf180mcu_fd_sc_mcu7t5v0__inv_1 u49 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .I(ovf),
    .ZN(ovfn));
 gf180mcu_fd_sc_mcu7t5v0__and3_1 u50 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .A3(ovfn),
    .A1(z0),
    .A2(z1),
    .Z(zero));
 gf180mcu_fd_sc_mcu7t5v0__tiel u51 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .ZN(lo));
 gf180mcu_fd_sc_mcu7t5v0__mux2_1 u52 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .S(ui_in[0]),
    .Z(uo_out[0]),
    .I0(\cnt[0] ),
    .I1(lo));
 gf180mcu_fd_sc_mcu7t5v0__mux2_1 u53 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .S(ui_in[0]),
    .Z(uo_out[1]),
    .I0(\cnt[1] ),
    .I1(lo));
 gf180mcu_fd_sc_mcu7t5v0__mux2_1 u54 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .S(ui_in[0]),
    .Z(uo_out[2]),
    .I0(\cnt[2] ),
    .I1(lo));
 gf180mcu_fd_sc_mcu7t5v0__mux2_1 u55 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .S(ui_in[0]),
    .Z(uo_out[3]),
    .I0(\cnt[3] ),
    .I1(lo));
 gf180mcu_fd_sc_mcu7t5v0__mux2_1 u56 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .S(ui_in[0]),
    .Z(uo_out[4]),
    .I0(\cnt[4] ),
    .I1(lo));
 gf180mcu_fd_sc_mcu7t5v0__mux2_1 u57 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .S(ui_in[0]),
    .Z(uo_out[5]),
    .I0(\cnt[5] ),
    .I1(run_q));
 gf180mcu_fd_sc_mcu7t5v0__mux2_1 u58 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .S(ui_in[0]),
    .Z(uo_out[6]),
    .I0(\cnt[6] ),
    .I1(ovf));
 gf180mcu_fd_sc_mcu7t5v0__mux2_1 u59 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .S(ui_in[0]),
    .Z(uo_out[7]),
    .I0(\cnt[7] ),
    .I1(zero));
 gf180mcu_fd_sc_mcu7t5v0__inv_1 u60 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .I(path0),
    .ZN(p0n));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 u61 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .Z(s5),
    .A1(en),
    .A2(p0n));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 u62 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .Z(s3),
    .A1(en),
    .A2(path0));
 gf180mcu_fd_sc_mcu7t5v0__inv_1 u63 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .I(src0),
    .ZN(s0n));
 gf180mcu_fd_sc_mcu7t5v0__inv_1 u64 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .I(src1),
    .ZN(s1n));
 gf180mcu_fd_sc_mcu7t5v0__and3_1 u65 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .Z(se),
    .A1(gate),
    .A3(s0n),
    .A2(s1n));
 gf180mcu_fd_sc_mcu7t5v0__and3_1 u66 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .Z(so),
    .A1(gate),
    .A2(src1),
    .A3(s0n));
 gf180mcu_fd_sc_mcu7t5v0__and3_1 u67 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .Z(sc),
    .A1(gate),
    .A3(src0),
    .A2(src1));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 g1 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .A2(rst_n),
    .Z(en),
    .A1(path1));
 gf180mcu_fd_sc_mcu7t5v0__inv_1 g2 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .ZN(enb),
    .I(en));
 gf180mcu_fd_sc_mcu7t5v0__and2_1 g4 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND),
    .A1(evt),
    .A2(en),
    .Z(evti));
 // physical-only cells of the standard-cell block (decap fillers, fillers, well ties), from its routed DEF
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_0_Left (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_0_Right (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie TAP_ROW_0_1 (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie TAP_ROW_0_2 (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_1_Left (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_1_Right (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie TAP_ROW_1_2 (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_2_Left (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_2_Right (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie TAP_ROW_2_1 (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_3_Left (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_3_Right (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie TAP_ROW_3_2 (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_4_Left (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_4_Right (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie TAP_ROW_4_1 (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_5_Left (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_5_Right (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie TAP_ROW_5_2 (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_6_Left (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_6_Right (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie TAP_ROW_6_1 (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_7_Left (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_7_Right (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie TAP_ROW_7_2 (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_8_Left (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_8_Right (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie TAP_ROW_8_1 (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_9_Left (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_9_Right (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie TAP_ROW_9_2 (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_10_Left (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_10_Right (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie TAP_ROW_10_1 (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_11_Left (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_11_Right (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie TAP_ROW_11_2 (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_12_Left (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_12_Right (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie TAP_ROW_12_1 (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_13_Left (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_13_Right (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie TAP_ROW_13_2 (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_14_Left (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_14_Right (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie TAP_ROW_14_1 (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_15_Left (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie PHY_EDGE_ROW_15_Right (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie TAP_ROW_15_1 (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__filltie TAP_ROW_15_2 (.VDD(VPWR), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_1 FILLER_0_2 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fillcap_16 FILLER_0_41 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fillcap_8 FILLER_0_57 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fillcap_4 FILLER_0_65 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_1 FILLER_0_69 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fillcap_4 FILLER_0_72 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_1 FILLER_0_76 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_2 FILLER_1_67 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_1 FILLER_1_69 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fillcap_4 FILLER_1_72 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_1 FILLER_1_76 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_2 FILLER_2_32 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_1 FILLER_2_34 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fillcap_4 FILLER_2_51 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fillcap_4 FILLER_2_73 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_2 FILLER_3_54 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fillcap_4 FILLER_3_72 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_1 FILLER_3_76 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_2 FILLER_4_24 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_1 FILLER_4_26 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fillcap_4 FILLER_4_31 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_2 FILLER_4_75 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fillcap_4 FILLER_5_66 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fillcap_4 FILLER_5_72 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_1 FILLER_5_76 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fillcap_4 FILLER_6_24 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_2 FILLER_6_28 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_1 FILLER_6_30 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fillcap_4 FILLER_6_71 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_2 FILLER_6_75 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fillcap_4 FILLER_7_66 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fillcap_4 FILLER_7_72 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_1 FILLER_7_76 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fillcap_4 FILLER_8_71 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_2 FILLER_8_75 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fillcap_4 FILLER_9_66 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fillcap_4 FILLER_9_72 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_1 FILLER_9_76 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_1 FILLER_10_30 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_2 FILLER_10_75 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fillcap_4 FILLER_11_72 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_1 FILLER_11_76 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_2 FILLER_12_2 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_1 FILLER_12_8 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_1 FILLER_12_21 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fillcap_4 FILLER_12_71 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_2 FILLER_12_75 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fillcap_4 FILLER_13_72 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_1 FILLER_13_76 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fillcap_4 FILLER_14_71 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_2 FILLER_14_75 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fillcap_8 FILLER_15_2 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_1 FILLER_15_10 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_2 FILLER_15_19 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_1 FILLER_15_21 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_2 FILLER_15_55 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fillcap_4 FILLER_15_72 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));
 gf180mcu_fd_sc_mcu7t5v0__fill_1 FILLER_15_76 (.VDD(VPWR), .VNW(VPWR), .VPW(VGND), .VSS(VGND));

 tileGvw1_ANA u_ana (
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
 // two MOS decoupling capacitors (layout cells tileGvw1_CD0/CD1: one nfet_03v3 each, W 2 um L 14 um, gate on VPWR)
 tileGvw1_CD0 u_cd0 (.d(VGND), .g(VPWR), .b(VGND));
 tileGvw1_CD1 u_cd1 (.d(VGND), .g(VPWR), .b(VGND));
endmodule

`ifndef SIM
(* blackbox *)
module tileGvw1_ANA (VDD, VSS, D0, D1, D2, D3, D4, D5, TAP0, TAP1, TAP2, TRIM0, TRIM1, TRIM2, S3, S5, SE, SO, SC, SEED, EVT, ENB);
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

(* blackbox *)
module tileGvw1_CD0 (d, g, b);
 inout d;
 inout g;
 inout b;
endmodule

(* blackbox *)
module tileGvw1_CD1 (d, g, b);
 inout d;
 inout g;
 inout b;
endmodule

