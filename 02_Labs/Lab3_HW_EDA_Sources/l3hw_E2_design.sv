// DSD Lab 3 Homework (Midterm HW) - Exercise E2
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

// --- Source: E2_shift_sipo.v ---
// E2 - 4-bit serial-in parallel-out shift register (book Section 17.8): q <= {q[2:0], sin}, sout = q[3]
//      uses dff_gl (D4)
module sipo4_gl (input sin, clk, clrn, output [3:0] q, output sout);
  wire [3:0] qn;
  dff_gl f0 (.d(sin),  .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[0]), .qn(qn[0]));
  dff_gl f1 (.d(q[0]), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[1]), .qn(qn[1]));
  dff_gl f2 (.d(q[1]), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[2]), .qn(qn[2]));
  dff_gl f3 (.d(q[2]), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[3]), .qn(qn[3]));
  buf g1 (sout, q[3]);
endmodule
