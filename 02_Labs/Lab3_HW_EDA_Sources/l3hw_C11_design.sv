// DSD Lab 3 Homework (Midterm HW) - Exercise C11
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

// --- Source: C11_shifter.v ---
// C11 - 4-bit logical left barrel shifter (book Section 17.5): y = a << sh, sh = 0..3
//       stage 1 shifts by 1 when sh[0] = 1, stage 2 shifts by 2 when sh[1] = 1; uses mux2_gl (C1)
module shl4_gl (input [3:0] a, input [1:0] sh, output [3:0] y);
  wire [3:0] t;
  mux2_gl s10 (.i0(a[0]), .i1(1'b0), .s(sh[0]), .y(t[0]));
  mux2_gl s11 (.i0(a[1]), .i1(a[0]), .s(sh[0]), .y(t[1]));
  mux2_gl s12 (.i0(a[2]), .i1(a[1]), .s(sh[0]), .y(t[2]));
  mux2_gl s13 (.i0(a[3]), .i1(a[2]), .s(sh[0]), .y(t[3]));
  mux2_gl s20 (.i0(t[0]), .i1(1'b0), .s(sh[1]), .y(y[0]));
  mux2_gl s21 (.i0(t[1]), .i1(1'b0), .s(sh[1]), .y(y[1]));
  mux2_gl s22 (.i0(t[2]), .i1(t[0]), .s(sh[1]), .y(y[2]));
  mux2_gl s23 (.i0(t[3]), .i1(t[1]), .s(sh[1]), .y(y[3]));
endmodule
