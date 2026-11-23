// DSD Lab 3 Homework (Midterm HW) - Exercise E7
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

// --- Source: E7_bcd_cnt.v ---
// E7 - BCD (modulo-10) synchronous up counter with T flip-flops: 0, 1, ..., 9, 0, ...
//      t0 = 1, t1 = q0 q3', t2 = q0 q1, t3 = q0 q1 q2 + q0 q3 ; carry = q0 q3 (count = 9)
//      uses tff_gl (D5)
module bcd_cnt_gl (input clk, clrn, output [3:0] q, output carry);
  wire [3:0] qn;
  wire t1, t2, t3, t3a;
  and a1 (t1, q[0], qn[3]);
  and a2 (t2, q[0], q[1]);
  and a3 (t3a, q[0], q[1], q[2]);
  and a4 (carry, q[0], q[3]);
  or  o3 (t3, t3a, carry);
  tff_gl f0 (.t(1'b1), .clk(clk), .clrn(clrn), .q(q[0]), .qn(qn[0]));
  tff_gl f1 (.t(t1),   .clk(clk), .clrn(clrn), .q(q[1]), .qn(qn[1]));
  tff_gl f2 (.t(t2),   .clk(clk), .clrn(clrn), .q(q[2]), .qn(qn[2]));
  tff_gl f3 (.t(t3),   .clk(clk), .clrn(clrn), .q(q[3]), .qn(qn[3]));
endmodule
