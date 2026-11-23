// DSD Lab 3 Homework (Midterm HW) - Exercise F2
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
`timescale 1ns/1ps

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

// --- Source: F2_mealy101.v ---
// F2 - Mealy sequence detector for "101" (overlapping): only three states
//      A = 00 (start), B = 01 (saw 1), C = 10 (saw 10); in C an input 1 gives z = 1 and goes to B
//      D1 = q0 x'      D0 = x      z = q1 x   (z depends on the INPUT: it appears one clock earlier than Moore)
//      uses dff_gl (D4)
module mealy101_gl (input x, clk, clrn, output z, output [1:0] q);
  wire xn, d1;
  wire [1:0] qn;
  not g0 (xn, x);
  and g1 (d1, q[0], xn);
  and g2 (z, q[1], x);
  dff_gl f1 (.d(d1), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[1]), .qn(qn[1]));
  dff_gl f0 (.d(x),  .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[0]), .qn(qn[0]));
endmodule
