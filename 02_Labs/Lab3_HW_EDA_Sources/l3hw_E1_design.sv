// DSD Lab 3 Homework (Midterm HW) - Exercise E1
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
`timescale 1ns/1ps

// --- Source: C1_mux2.v ---
// C1 - Gate-level 2:1 multiplexer (Lab 1 Experiment 5) and a 4-bit wide 2:1 multiplexer
//      y = i0 s' + i1 s
module mux2_gl (input i0, i1, s, output y);
  wire sn, t0, t1;
  not g1 (sn, s);
  and g2 (t0, i0, sn);
  and g3 (t1, i1, s);
  or  g4 (y, t0, t1);
endmodule

module mux2x4_gl (input [3:0] i0, i1, input s, output [3:0] y);
  mux2_gl m0 (.i0(i0[0]), .i1(i1[0]), .s(s), .y(y[0]));
  mux2_gl m1 (.i0(i0[1]), .i1(i1[1]), .s(s), .y(y[1]));
  mux2_gl m2 (.i0(i0[2]), .i1(i1[2]), .s(s), .y(y[2]));
  mux2_gl m3 (.i0(i0[3]), .i1(i1[3]), .s(s), .y(y[3]));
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

// --- Source: E1_reg4.v ---
// E1 - 4-bit register with load enable and asynchronous clear: q <= load ? din : q
//      uses mux2_gl (C1) and dff_gl (D4)
module reg4_gl (input [3:0] din, input load, clk, clrn, output [3:0] q);
  wire [3:0] d, qn;
  mux2_gl m0 (.i0(q[0]), .i1(din[0]), .s(load), .y(d[0]));
  mux2_gl m1 (.i0(q[1]), .i1(din[1]), .s(load), .y(d[1]));
  mux2_gl m2 (.i0(q[2]), .i1(din[2]), .s(load), .y(d[2]));
  mux2_gl m3 (.i0(q[3]), .i1(din[3]), .s(load), .y(d[3]));
  dff_gl f0 (.d(d[0]), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[0]), .qn(qn[0]));
  dff_gl f1 (.d(d[1]), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[1]), .qn(qn[1]));
  dff_gl f2 (.d(d[2]), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[2]), .qn(qn[2]));
  dff_gl f3 (.d(d[3]), .clk(clk), .clrn(clrn), .prn(1'b1), .q(q[3]), .qn(qn[3]));
endmodule
