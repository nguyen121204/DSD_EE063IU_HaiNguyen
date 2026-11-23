// DSD Lab 3 Homework (Midterm HW) - Exercise B8
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
`timescale 1ns/1ps

// --- Source: B8_comparator.v ---
// B8 - 4-bit magnitude comparator (extension of book Example 3.4, Equation 3.2)
//      e_i = (a_i ^ b_i)'  (bit i equal)
//      lt = a3'b3 + e3 a2'b2 + e3 e2 a1'b1 + e3 e2 e1 a0'b0
//      eq = e3 e2 e1 e0
//      gt = a3 b3' + e3 a2 b2' + e3 e2 a1 b1' + e3 e2 e1 a0 b0'
module cmp4_gl (input [3:0] a, b, output lt, eq, gt);
  wire [3:0] e, an, bn;
  wire l3, l2, l1, l0, g3, g2, g1, g0;
  xnor xe0 (e[0], a[0], b[0]);  not na0 (an[0], a[0]);  not nb0 (bn[0], b[0]);
  xnor xe1 (e[1], a[1], b[1]);  not na1 (an[1], a[1]);  not nb1 (bn[1], b[1]);
  xnor xe2 (e[2], a[2], b[2]);  not na2 (an[2], a[2]);  not nb2 (bn[2], b[2]);
  xnor xe3 (e[3], a[3], b[3]);  not na3 (an[3], a[3]);  not nb3 (bn[3], b[3]);
  and al3 (l3, an[3], b[3]);
  and al2 (l2, e[3], an[2], b[2]);
  and al1 (l1, e[3], e[2], an[1], b[1]);
  and al0 (l0, e[3], e[2], e[1], an[0], b[0]);
  or  ol  (lt, l3, l2, l1, l0);
  and ag3 (g3, a[3], bn[3]);
  and ag2 (g2, e[3], a[2], bn[2]);
  and ag1 (g1, e[3], e[2], a[1], bn[1]);
  and ag0 (g0, e[3], e[2], e[1], a[0], bn[0]);
  or  og  (gt, g3, g2, g1, g0);
  and aeq (eq, e[3], e[2], e[1], e[0]);
endmodule
