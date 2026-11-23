// DSD Lab 3 Homework (Midterm HW) - Exercise E10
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

// --- Source: E10_gray_cnt.v ---
// E10 - 3-bit Gray-code counter: 000 001 011 010 110 111 101 100 000 ... (one bit changes per clock)
//       D2 = q1 q0' + q2 q0      D1 = q2' q0 + q1 q0'      D0 = q2 q1 + q2' q1' = (q2 ^ q1)'
//       uses dff_gl (D4)
module gray_cnt3_gl (input clk, clrn, output [2:0] q);
  wire [2:0] qn, d;
  wire a1, a2, b1, b2;
  and g1 (a1, q[1], qn[0]);
  and g2 (a2, q[2], q[0]);
  or  g3 (d[2], a1, a2);
  and g4 (b1, qn[2], q[0]);
  or  g5 (d[1], b1, a1);
  xnor g6 (d[0], q[2], q[1]);
  dff_gl f2 (.d(d[2]), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[2]), .qn(qn[2]));
  dff_gl f1 (.d(d[1]), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[1]), .qn(qn[1]));
  dff_gl f0 (.d(d[0]), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[0]), .qn(qn[0]));
endmodule
