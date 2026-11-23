// DSD Lab 3 Homework (Midterm HW) - Exercise F3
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

// --- Source: D4_dff_6nand.v ---
// D4 - Edge-triggered D flip-flop with six NAND gates and asynchronous active-low preset / clear
//      (the classic 7474 circuit: three SR latches).  This is THE storage element of Parts D - G:
//      every register, counter and state machine that follows is built from dff_gl.
module dff_gl (input d, clk, clrn, prn, output q, qn);
  wire n1, n2, n3, n4;
  //      q = NAND(prn, n2, qn); qn = NAND(clrn, n3, q)  - every gate with #1
  nand #1 g1 (n1, prn,  n4, n2);
  nand #1 g2 (n2, clrn, n1, clk);
  nand #1 g3 (n3, n2,   clk, n4);
  nand #1 g4 (n4, clrn, n3, d);
  nand #1 g5 (q,  prn,  n2, qn);
  nand #1 g6 (qn, clrn, n3, q);
endmodule

// --- Source: F3_serial_adder.v ---
// F3 - Serial adder (book Section 4.6): one full adder plus a D flip-flop that remembers the carry
//      the operands arrive one bit per clock, LSB first; s is valid before each rising edge
//      uses full_adder_gl (B2) and dff_gl (D4); clrn clears the carry before a new addition
module serial_adder_gl (input a, b, clk, clrn, output s, cout_q);
  wire c, cn;
  wire cnext;
  full_adder_gl fa (.a(a), .b(b), .cin(c), .s(s), .cout(cnext));
  dff_gl cff (.d(cnext), .clk(clk), .clrn(clrn), .prn(1'b1), .q(c), .qn(cn));
  buf g1 (cout_q, c);
endmodule
