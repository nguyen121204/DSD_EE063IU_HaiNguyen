// DSD Lab 3 Homework (Midterm HW) - Exercise A6
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
`timescale 1ns/1ps

// --- Source: A6_majority.v ---
// A6 - 3-input majority circuit (book Example 3.5): z = ab + ac + bc
//      (a) with built-in primitives   (b) as a user-defined primitive (UDP, book Section 3.2)
module majority3_gl (input a, b, c, output z);
  wire ab, ac, bc;
  and g1 (ab, a, b);
  and g2 (ac, a, c);
  and g3 (bc, b, c);
  or  g4 (z, ab, ac, bc);
endmodule

primitive majority3_udp (z, a, b, c);
  output z;
  input  a, b, c;
  table
    0 0 0 : 0;      // first row given as an example
    0 0 1 : 0;
    0 1 0 : 0;
    0 1 1 : 1;
    1 0 0 : 0;
    1 0 1 : 1;
    1 1 0 : 1;
    1 1 1 : 1;
  endtable
endprimitive

module majority3_top (input a, b, c, output z_gl, z_udp);
  majority3_gl  u1 (.a(a), .b(b), .c(c), .z(z_gl));
  majority3_udp u2 (z_udp, a, b, c);
endmodule
