// DSD Lab 3 Homework (Midterm HW) - Exercise B9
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

// --- Source: B9_mult2x2.v ---
// B9 - 2 x 2 unsigned array multiplier: 4 AND gates (partial products) and 2 half adders
//      p = a * b, p is 4 bits
module mult2x2_gl (input [1:0] a, b, output [3:0] p);
  wire pp00, pp01, pp10, pp11, c1;
  and g0 (pp00, a[0], b[0]);
  and g1 (pp10, a[1], b[0]);
  and g2 (pp01, a[0], b[1]);
  and g3 (pp11, a[1], b[1]);
  buf g4 (p[0], pp00);
  half_adder_gl h1 (.a(pp10), .b(pp01), .s(p[1]), .c(c1));
  half_adder_gl h2 (.a(pp11), .b(c1),   .s(p[2]), .c(p[3]));
endmodule
