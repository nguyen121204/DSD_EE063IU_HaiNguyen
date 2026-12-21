// DSD Lab 3 Homework (Midterm HW) - Exercise E6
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

// --- Source: D5_jk_t_ff.v ---
// D5 - JK flip-flop and T flip-flop built from dff_gl (D4) plus gates
//      JK: Q+ = J Q' + K' Q (book Equation 2.17)     T: Q+ = T ^ Q
module jkff_gl (input j, k, clk, clrn, output q, qn);
  wire kn, t1, t2, d;
  not g1 (kn, k);
  and g2 (t1, j, qn);
  and g3 (t2, kn, q);
  or  g4 (d, t1, t2);
  dff_gl ff (.d(d), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q), .qn(qn));
endmodule

module tff_gl (input t, clk, clrn, output q, qn);
  wire d;
  xor g1 (d, t, q);
  dff_gl ff (.d(d), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q), .qn(qn));
endmodule

// --- Source: E6_down_cnt_jk.v ---
// E6 - Modulo-8 count-down counter with JK flip-flops (book Section 2.4.1, Equation 2.19)
//      y1 y2 y3, y3 = low-order bit:  Jy1 = Ky1 = y2'y3',  Jy2 = Ky2 = y3',  Jy3 = Ky3 = 1
//      uses jkff_gl (D5); q = {y1, y2, y3}
module down_cnt8_jk (input clk, clrn, output [2:0] q);
  wire [2:0] qn;
  wire j1;
  and a1 (j1, qn[1], qn[0]);
  jkff_gl f3 (.j(1'b1),  .k(1'b1),  .clk(clk), .clrn(clrn), .q(q[0]), .qn(qn[0]));
  jkff_gl f2 (.j(qn[0]), .k(qn[0]), .clk(clk), .clrn(clrn), .q(q[1]), .qn(qn[1]));
  jkff_gl f1 (.j(j1),    .k(j1),    .clk(clk), .clrn(clrn), .q(q[2]), .qn(qn[2]));
endmodule
