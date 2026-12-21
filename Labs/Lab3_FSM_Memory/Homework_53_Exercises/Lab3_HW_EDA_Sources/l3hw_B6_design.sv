// DSD Lab 3 Homework (Midterm HW) - Exercise B6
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

// --- Source: B6_addsub4.v ---
// B6 - 4-bit adder/subtractor (book Section 5.2): m = 0 -> s = a + b, m = 1 -> s = a - b = a + ~b + 1
//      v = signed overflow = c3 ^ c4 ; uses full_adder_gl from B2
module addsub4_gl (input [3:0] a, b, input m, output [3:0] s, output cout, v);
  wire [3:0] bx;
  wire c1, c2, c3;
  xor x0 (bx[0], b[0], m);
  xor x1 (bx[1], b[1], m);
  xor x2 (bx[2], b[2], m);
  xor x3 (bx[3], b[3], m);
  full_adder_gl f0 (.a(a[0]), .b(bx[0]), .cin(m),  .s(s[0]), .cout(c1));
  full_adder_gl f1 (.a(a[1]), .b(bx[1]), .cin(c1), .s(s[1]), .cout(c2));
  full_adder_gl f2 (.a(a[2]), .b(bx[2]), .cin(c2), .s(s[2]), .cout(c3));
  full_adder_gl f3 (.a(a[3]), .b(bx[3]), .cin(c3), .s(s[3]), .cout(cout));
  xor xv (v, c3, cout);
endmodule
