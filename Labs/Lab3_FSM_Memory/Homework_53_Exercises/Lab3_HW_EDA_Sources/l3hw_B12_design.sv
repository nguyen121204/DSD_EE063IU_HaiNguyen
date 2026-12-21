// DSD Lab 3 Homework (Midterm HW) - Exercise B12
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

// --- Source: B12_inc_neg.v ---
// B12 - 4-bit incrementer (half-adder chain) and two's complement negator (invert, then increment)
module inc4_gl (input [3:0] a, output [3:0] y, output cout);
  wire c1, c2, c3;
  half_adder_gl h0 (.a(a[0]), .b(1'b1), .s(y[0]), .c(c1));
  half_adder_gl h1 (.a(a[1]), .b(c1),   .s(y[1]), .c(c2));
  half_adder_gl h2 (.a(a[2]), .b(c2),   .s(y[2]), .c(c3));
  half_adder_gl h3 (.a(a[3]), .b(c3),   .s(y[3]), .c(cout));
endmodule

module neg4_gl (input [3:0] a, output [3:0] y);
  wire [3:0] an;
  wire c;
  not n0 (an[0], a[0]);
  not n1 (an[1], a[1]);
  not n2 (an[2], a[2]);
  not n3 (an[3], a[3]);
  inc4_gl u (.a(an), .y(y), .cout(c));
endmodule

module incneg_top (input [3:0] a, output [3:0] inc, neg, output cout);
  inc4_gl u1 (.a(a), .y(inc), .cout(cout));
  neg4_gl u2 (.a(a), .y(neg));
endmodule
