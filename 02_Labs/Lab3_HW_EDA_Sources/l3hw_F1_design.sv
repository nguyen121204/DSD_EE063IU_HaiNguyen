// DSD Lab 3 Homework (Midterm HW) - Exercise F1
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

// --- Source: F1_moore101.v ---
// F1 - Moore sequence detector for "101" (overlapping), gate level with D flip-flops
//      S0 = 00 (start), S1 = 01 (saw 1), S2 = 10 (saw 10), S3 = 11 (saw 101, z = 1)
//      D1 = q0 x' + q1 q0' x      D0 = x      z = q1 q0       uses dff_gl (D4)
module moore101_gl (input x, clk, clrn, output z, output [1:0] q);
  wire xn, t1, t2, d1;
  wire [1:0] qn;
  not g0 (xn, x);
  and g1 (t1, q[0], xn);
  and g2 (t2, q[1], qn[0], x);
  or  g3 (d1, t1, t2);
  and g4 (z, q[1], q[0]);
  dff_gl f1 (.d(d1), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[1]), .qn(qn[1]));
  dff_gl f0 (.d(x),  .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[0]), .qn(qn[0]));
endmodule
