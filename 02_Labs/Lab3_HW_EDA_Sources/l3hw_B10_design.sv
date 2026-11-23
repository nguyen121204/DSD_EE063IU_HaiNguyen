// DSD Lab 3 Homework (Midterm HW) - Exercise B10
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
`timescale 1ns/1ps

// --- Source: B2_fa_from_ha.v ---
// B2 - Gate-level half adder and full adder built from two half adders and an OR gate
//      These two modules are reused by many later exercises (B5, B6, B9, B10, B11, B12, C12, F3).
module half_adder_gl (input a, b, output s, c);
  xor g1 (s, a, b);
  and g2 (c, a, b);
endmodule

module full_adder_gl (input a, b, cin, output s, cout);
  wire s1, c1, c2;
  half_adder_gl h1 (.a(a),  .b(b),   .s(s1), .c(c1));
  half_adder_gl h2 (.a(s1), .b(cin), .s(s),  .c(c2));
  or g3 (cout, c1, c2);
endmodule

// --- Source: B5_rca.v ---
// B5 - 4-bit ripple-carry adder (Lab 1 Experiment 4) and 8-bit adder from two 4-bit adders
//      uses full_adder_gl from B2
module rca4_gl (input [3:0] a, b, input cin, output [3:0] s, output cout);
  wire c1, c2, c3;
  full_adder_gl f0 (.a(a[0]), .b(b[0]), .cin(cin), .s(s[0]), .cout(c1));
  full_adder_gl f1 (.a(a[1]), .b(b[1]), .cin(c1),  .s(s[1]), .cout(c2));
  full_adder_gl f2 (.a(a[2]), .b(b[2]), .cin(c2),  .s(s[2]), .cout(c3));
  full_adder_gl f3 (.a(a[3]), .b(b[3]), .cin(c3),  .s(s[3]), .cout(cout));
endmodule

module rca8_gl (input [7:0] a, b, input cin, output [7:0] s, output cout);
  wire c4;
  rca4_gl lo (.a(a[3:0]), .b(b[3:0]), .cin(cin), .s(s[3:0]), .cout(c4));
  rca4_gl hi (.a(a[7:4]), .b(b[7:4]), .cin(c4),  .s(s[7:4]), .cout(cout));
endmodule

// --- Source: B10_mult4x4.v ---
// B10 - 4 x 4 unsigned array multiplier (book Section 6.4): 16 AND gates and three rows of 4-bit adders
//       row j adds partial product j (a & b_j) to the shifted running sum; uses rca4_gl (B5)
module mult4x4_gl (input [3:0] a, b, output [7:0] p);
  wire [3:0] pp0, pp1, pp2, pp3;     // pp_j[i] = a[i] & b[j]
  wire [3:0] s1, s2, s3;
  wire c1, c2, c3;
  and a00 (pp0[0], a[0], b[0]);  and a10 (pp0[1], a[1], b[0]);  and a20 (pp0[2], a[2], b[0]);  and a30 (pp0[3], a[3], b[0]);
  and a01 (pp1[0], a[0], b[1]);  and a11 (pp1[1], a[1], b[1]);  and a21 (pp1[2], a[2], b[1]);  and a31 (pp1[3], a[3], b[1]);
  and a02 (pp2[0], a[0], b[2]);  and a12 (pp2[1], a[1], b[2]);  and a22 (pp2[2], a[2], b[2]);  and a32 (pp2[3], a[3], b[2]);
  and a03 (pp3[0], a[0], b[3]);  and a13 (pp3[1], a[1], b[3]);  and a23 (pp3[2], a[2], b[3]);  and a33 (pp3[3], a[3], b[3]);
  buf bp0 (p[0], pp0[0]);
  rca4_gl r1 (.a(pp1), .b({1'b0, pp0[3:1]}), .cin(1'b0), .s(s1), .cout(c1));
  buf bp1 (p[1], s1[0]);
  rca4_gl r2 (.a(pp2), .b({c1, s1[3:1]}),    .cin(1'b0), .s(s2), .cout(c2));
  buf bp2 (p[2], s2[0]);
  rca4_gl r3 (.a(pp3), .b({c2, s2[3:1]}),    .cin(1'b0), .s(s3), .cout(c3));
  buf bp3 (p[3], s3[0]);
  buf bp4 (p[4], s3[1]);
  buf bp5 (p[5], s3[2]);
  buf bp6 (p[6], s3[3]);
  buf bp7 (p[7], c3);
endmodule
