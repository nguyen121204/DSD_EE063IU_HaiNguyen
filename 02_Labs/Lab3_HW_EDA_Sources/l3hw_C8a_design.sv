// DSD Lab 3 Homework (Midterm HW) - Exercise C8a
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
`timescale 1ns/1ps

// --- Source: C8_encoders.v ---
// C8 - 8:3 encoder (book Equation 2.13) and 4:2 priority encoder with a valid output
//      8:3 (exactly one input is 1):  y2 = x4+x5+x6+x7, y1 = x2+x3+x6+x7, y0 = x1+x3+x5+x7
//      4:2 priority (d3 highest):     y1 = d3 + d2, y0 = d3 + d2'd1, v = d3 + d2 + d1 + d0
module enc8to3_gl (input [7:0] x, output [2:0] y);
  or o2 (y[2], x[4], x[5], x[6], x[7]);
  or o1 (y[1], x[2], x[3], x[6], x[7]);
  or o0 (y[0], x[1], x[3], x[5], x[7]);
endmodule

module pri4to2_gl (input [3:0] d, output [1:0] y, output v);
  wire d2n, t;
  or  o1 (y[1], d[3], d[2]);
  not n2 (d2n, d[2]);
  and a1 (t, d2n, d[1]);
  or  o0 (y[0], d[3], t);
  or  ov (v, d[3], d[2], d[1], d[0]);
endmodule
