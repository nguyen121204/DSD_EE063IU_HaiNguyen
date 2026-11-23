// DSD Lab 3 Homework (Midterm HW) - Exercise B5a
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
