// DSD Lab 3 Homework (Midterm HW) - Exercise C4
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

// --- Source: C4_mux_function.v ---
// C4 - Implementing a Boolean function with a multiplexer (book Examples 2.12 - 2.13, map-entered variable)
//      F(A,B,C) = sum of minterms (1, 2, 6, 7).  A, B drive the select lines; C becomes a data input:
//      AB = 00 -> F = C,  AB = 01 -> F = C',  AB = 10 -> F = 0,  AB = 11 -> F = 1
module mux_func (input A, B, C, output F);
  wire Cn;
  not n1 (Cn, C);
  mux4_gl m (.d({1'b1, 1'b0, Cn, C}), .s({A, B}), .y(F));
endmodule
