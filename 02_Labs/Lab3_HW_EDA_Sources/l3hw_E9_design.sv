// DSD Lab 3 Homework (Midterm HW) - Exercise E9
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

// --- Source: E9_seq_counter.v ---
// E9 - Counter with an arbitrary sequence (book Example 3.21, Table 3.2), q = {y1, y2, y3, y4}, y4 = LSB
//      0000 0001 0011 0101 0111 1001 1011 1101 1111 0010 0100 0110 1000 1010 1100 1110 0000 ...
//      next-state equations (from the Karnaugh maps):
//      D1 = y1 y2' + y1 y3' + y1' y2 y3          D2 = y2 ^ y3
//      D3 = y1 y3' + y2 y3' + y4 y3' + y1 y2 y4  D4 = y1' y4 + y2' y4 + y3' y4 + y1' y2' y3'
//      uses dff_gl (D4)
module seq_cnt_gl (input clk, clrn, output [3:0] q);
  wire y1 = q[3], y2 = q[2], y3 = q[1], y4 = q[0];
  wire [3:0] qn, d;
  wire y1n = qn[3], y2n = qn[2], y3n = qn[1];
  wire a1, a2, a3, c1, c2, c3, c4, e1, e2, e3, e4;
  and g1 (a1, y1, y2n);
  and g2 (a2, y1, y3n);
  and g3 (a3, y1n, y2, y3);
  or  g4 (d[3], a1, a2, a3);
  xor g5 (d[2], y2, y3);
  and g6 (c1, y1, y3n);
  and g7 (c2, y2, y3n);
  and g8 (c3, y4, y3n);
  and g9 (c4, y1, y2, y4);
  or  g10 (d[1], c1, c2, c3, c4);
  and g11 (e1, y1n, y4);
  and g12 (e2, y2n, y4);
  and g13 (e3, y3n, y4);
  and g14 (e4, y1n, y2n, y3n);
  or  g15 (d[0], e1, e2, e3, e4);
  dff_gl f1 (.d(d[3]), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[3]), .qn(qn[3]));
  dff_gl f2 (.d(d[2]), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[2]), .qn(qn[2]));
  dff_gl f3 (.d(d[1]), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[1]), .qn(qn[1]));
  dff_gl f4 (.d(d[0]), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[0]), .qn(qn[0]));
endmodule
