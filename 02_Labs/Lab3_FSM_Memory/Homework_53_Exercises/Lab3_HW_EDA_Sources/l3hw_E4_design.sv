// DSD Lab 3 Homework (Midterm HW) - Exercise E4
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

// --- Source: E4_ripple_cnt.v ---
// E4 - 4-bit asynchronous (ripple) up counter: every stage toggles (d = qn) and is clocked by the
//      qn output of the previous stage.  Watch the ripple delay in the waveform! uses dff_gl (D4)
module ripple_cnt4_gl (input clk, clrn, output [3:0] q);
  wire [3:0] qn;
  dff_gl f0 (.d(qn[0]), .clk(clk),   .clrn(clrn), .prn(1'b1), .q(q[0]), .qn(qn[0]));
  dff_gl f1 (.d(qn[1]), .clk(qn[0]), .clrn(clrn), .prn(1'b1), .q(q[1]), .qn(qn[1]));
  dff_gl f2 (.d(qn[2]), .clk(qn[1]), .clrn(clrn), .prn(1'b1), .q(q[2]), .qn(qn[2]));
  dff_gl f3 (.d(qn[3]), .clk(qn[2]), .clrn(clrn), .prn(1'b1), .q(q[3]), .qn(qn[3]));
endmodule
