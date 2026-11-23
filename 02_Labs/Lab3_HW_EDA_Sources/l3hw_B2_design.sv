// DSD Lab 3 Homework (Midterm HW) - Exercise B2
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
