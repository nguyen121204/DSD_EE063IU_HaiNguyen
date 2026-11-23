// DSD Lab 3 Homework (Midterm HW) - Exercise E8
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

// --- Source: E8_ring_johnson.v ---
// E8 - 4-bit ring counter and 4-bit Johnson counter (book Table 2.11), q = {y1, y2, y3, y4}
//      ring:    shift right, y1 <= y4  (reset to 1000 with the asynchronous preset)  4 states
//      Johnson: shift right, y1 <= y4' (reset to 0000)                                8 states
//      uses dff_gl (D4)
module ring4_gl (input clk, rstn, output [3:0] q);
  wire [3:0] qn;
  dff_gl y1 (.d(q[0]), .clk(clk), .clrn(1'b1), .prn(rstn), .q(q[3]), .qn(qn[3]));
  dff_gl y2 (.d(q[3]), .clk(clk), .clrn(rstn), .prn(1'b1), .q(q[2]), .qn(qn[2]));
  dff_gl y3 (.d(q[2]), .clk(clk), .clrn(rstn), .prn(1'b1), .q(q[1]), .qn(qn[1]));
  dff_gl y4 (.d(q[1]), .clk(clk), .clrn(rstn), .prn(1'b1), .q(q[0]), .qn(qn[0]));
endmodule

module johnson4_gl (input clk, rstn, output [3:0] q);
  wire [3:0] qn;
  dff_gl y1 (.d(qn[0]), .clk(clk), .clrn(rstn), .prn(1'b1), .q(q[3]), .qn(qn[3]));
  dff_gl y2 (.d(q[3]),  .clk(clk), .clrn(rstn), .prn(1'b1), .q(q[2]), .qn(qn[2]));
  dff_gl y3 (.d(q[2]),  .clk(clk), .clrn(rstn), .prn(1'b1), .q(q[1]), .qn(qn[1]));
  dff_gl y4 (.d(q[1]),  .clk(clk), .clrn(rstn), .prn(1'b1), .q(q[0]), .qn(qn[0]));
endmodule

module ring_johnson_top (input clk, rstn, output [3:0] q_ring, q_john);
  ring4_gl    u1 (.clk(clk), .rstn(rstn), .q(q_ring));
  johnson4_gl u2 (.clk(clk), .rstn(rstn), .q(q_john));
endmodule
