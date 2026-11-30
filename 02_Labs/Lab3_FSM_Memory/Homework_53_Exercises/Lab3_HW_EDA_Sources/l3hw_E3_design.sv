// DSD Lab 3 Homework (Midterm HW) - Exercise E3
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
`timescale 1ns/1ps

// --- Source: C1_mux2.v ---
// C1 - Gate-level 2:1 multiplexer (Lab 1 Experiment 5) and a 4-bit wide 2:1 multiplexer
//      y = i0 s' + i1 s
module mux2_gl (input i0, i1, s, output y);
  wire sn, t0, t1;
  not g1 (sn, s);
  and g2 (t0, i0, sn);
  and g3 (t1, i1, s);
  or  g4 (y, t0, t1);
endmodule

module mux2x4_gl (input [3:0] i0, i1, input s, output [3:0] y);
  mux2_gl m0 (.i0(i0[0]), .i1(i1[0]), .s(s), .y(y[0]));
  mux2_gl m1 (.i0(i0[1]), .i1(i1[1]), .s(s), .y(y[1]));
  mux2_gl m2 (.i0(i0[2]), .i1(i1[2]), .s(s), .y(y[2]));
  mux2_gl m3 (.i0(i0[3]), .i1(i1[3]), .s(s), .y(y[3]));
endmodule

// --- Source: C2_mux4.v ---
// C2 - 4:1 multiplexer: (a) two-level AND-OR gates, (b) tree of three 2:1 multiplexers (uses mux2_gl, C1)
//      y = d0 s1's0' + d1 s1's0 + d2 s1 s0' + d3 s1 s0
module mux4_gl (input [3:0] d, input [1:0] s, output y);
  wire s0n, s1n, t0, t1, t2, t3;
  not n0 (s0n, s[0]);
  not n1 (s1n, s[1]);
  and a0 (t0, d[0], s1n,  s0n);
  and a1 (t1, d[1], s1n,  s[0]);
  and a2 (t2, d[2], s[1], s0n);
  and a3 (t3, d[3], s[1], s[0]);
  or  o1 (y, t0, t1, t2, t3);
endmodule

module mux4_tree (input [3:0] d, input [1:0] s, output y);
  wire ylo, yhi;
  mux2_gl m0 (.i0(d[0]), .i1(d[1]), .s(s[0]), .y(ylo));
  mux2_gl m1 (.i0(d[2]), .i1(d[3]), .s(s[0]), .y(yhi));
  mux2_gl m2 (.i0(ylo),  .i1(yhi),  .s(s[1]), .y(y));
endmodule

module mux4_top (input [3:0] d, input [1:0] s, output y_gate, y_tree);
  mux4_gl   u1 (.d(d), .s(s), .y(y_gate));
  mux4_tree u2 (.d(d), .s(s), .y(y_tree));
endmodule

// --- Source: D4_dff_6nand.v ---
// D4 - Edge-triggered D flip-flop with six NAND gates and asynchronous active-low preset / clear
//      (the classic 7474 circuit: three SR latches).  This is THE storage element of Parts D - G:
//      every register, counter and state machine that follows is built from dff_gl.
module dff_gl (input d, clk, clrn, prn, output q, qn);
  wire n1, n2, n3, n4;
  //      q = NAND(prn, n2, qn); qn = NAND(clrn, n3, q)  - every gate with #1
  nand #1 g1 (n1, prn,  n4, n2);
  nand #1 g2 (n2, clrn, n1, clk);
  nand #1 g3 (n3, n2,   clk, n4);
  nand #1 g4 (n4, clrn, n3, d);
  nand #1 g5 (q,  prn,  n2, qn);
  nand #1 g6 (qn, clrn, n3, q);
endmodule

// --- Source: E3_univ_shift.v ---
// E3 - 4-bit universal shift register (like the 74194), uses mux4_gl (C2) and dff_gl (D4)
//      mode = 00 hold, 01 shift right (q <= {sr_in, q[3:1]}), 10 shift left (q <= {q[2:0], sl_in}), 11 load din
module ushift4_gl (input [3:0] din, input [1:0] mode, input sr_in, sl_in, clk, clrn, output [3:0] q);
  wire [3:0] d, qn;
  mux4_gl m0 (.d({din[0], sl_in, q[1],  q[0]}), .s(mode), .y(d[0]));
  mux4_gl m1 (.d({din[1], q[0],  q[2],  q[1]}), .s(mode), .y(d[1]));
  mux4_gl m2 (.d({din[2], q[1],  q[3],  q[2]}), .s(mode), .y(d[2]));
  mux4_gl m3 (.d({din[3], q[2],  sr_in, q[3]}), .s(mode), .y(d[3]));
  dff_gl f0 (.d(d[0]), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[0]), .qn(qn[0]));
  dff_gl f1 (.d(d[1]), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[1]), .qn(qn[1]));
  dff_gl f2 (.d(d[2]), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[2]), .qn(qn[2]));
  dff_gl f3 (.d(d[3]), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[3]), .qn(qn[3]));
endmodule
