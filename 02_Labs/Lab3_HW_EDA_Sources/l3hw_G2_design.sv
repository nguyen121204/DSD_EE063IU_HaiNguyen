// DSD Lab 3 Homework (Midterm HW) - Exercise G2
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
`timescale 1ns/1ps

// --- Source: B2_fa_from_ha.v ---
// B2 - Gate-level half adder and full adder built from two half adders and an OR gate
//      These two modules are reused by many later exercises (B5, B6, B9, B10, B11, B12, C12, F3).
module half_adder_gl (input a, b, output s, c);
  xor g1 (s, a, b);
  and g2 (c, a, b);
endmodule

module full_adder_gl (input a, b, cin, output s, cout);
  wire s1, c1, c2;
  half_adder_gl h1 (.a(a),  .b(b),   .s(s1), .c(c1));
  half_adder_gl h2 (.a(s1), .b(cin), .s(s),  .c(c2));
  or g3 (cout, c1, c2);
endmodule

// --- Source: B6_addsub4.v ---
// B6 - 4-bit adder/subtractor (book Section 5.2): m = 0 -> s = a + b, m = 1 -> s = a - b = a + ~b + 1
//      v = signed overflow = c3 ^ c4 ; uses full_adder_gl from B2
module addsub4_gl (input [3:0] a, b, input m, output [3:0] s, output cout, v);
  wire [3:0] bx;
  wire c1, c2, c3;
  xor x0 (bx[0], b[0], m);
  xor x1 (bx[1], b[1], m);
  xor x2 (bx[2], b[2], m);
  xor x3 (bx[3], b[3], m);
  full_adder_gl f0 (.a(a[0]), .b(bx[0]), .cin(m),  .s(s[0]), .cout(c1));
  full_adder_gl f1 (.a(a[1]), .b(bx[1]), .cin(c1), .s(s[1]), .cout(c2));
  full_adder_gl f2 (.a(a[2]), .b(bx[2]), .cin(c2), .s(s[2]), .cout(c3));
  full_adder_gl f3 (.a(a[3]), .b(bx[3]), .cin(c3), .s(s[3]), .cout(cout));
  xor xv (v, c3, cout);
endmodule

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

// --- Source: C2_mux4.v ---
// C2 - 4:1 multiplexer: (a) two-level AND-OR gates, (b) tree of three 2:1 multiplexers (uses mux2_gl, C1)
//      y = d0 s1's0' + d1 s1's0 + d2 s1 s0' + d3 s1 s0
module mux4_gl (input [3:0] d, input [1:0] s, output y);
  wire s0n, s1n, t0, t1, t2, t3;
  not n0 (s0n, s[0]);
  not n1 (s1n, s[1]);
  and a0 (t0, d[0], s1n,  s0n);
  and a1 (t1, d[1], s1n,  s[0]);
  and a2 (t2, d[2], s[1], s0n);
  and a3 (t3, d[3], s[1], s[0]);
  or  o1 (y, t0, t1, t2, t3);
endmodule

module mux4_tree (input [3:0] d, input [1:0] s, output y);
  wire ylo, yhi;
  mux2_gl m0 (.i0(d[0]), .i1(d[1]), .s(s[0]), .y(ylo));
  mux2_gl m1 (.i0(d[2]), .i1(d[3]), .s(s[0]), .y(yhi));
  mux2_gl m2 (.i0(ylo),  .i1(yhi),  .s(s[1]), .y(y));
endmodule

module mux4_top (input [3:0] d, input [1:0] s, output y_gate, y_tree);
  mux4_gl   u1 (.d(d), .s(s), .y(y_gate));
  mux4_tree u2 (.d(d), .s(s), .y(y_tree));
endmodule

// --- Source: C12_alu4.v ---
// C12 - 4-bit ALU (book Section 17.6), the heart of a CPU
//       op = 00 AND, 01 OR, 10 ADD, 11 SUB ; flags: cout (carry), v (overflow, ADD/SUB), zero
//       uses addsub4_gl (B6), mux4_gl (C2); m of the adder/subtractor = op[0]
module alu4_gl (input [3:0] a, b, input [1:0] op, output [3:0] y, output cout, v, zero);
  wire [3:0] yand, yor, ysum;
  wire c_as, v_as;
  and a0 (yand[0], a[0], b[0]);  or o0 (yor[0], a[0], b[0]);
  and a1 (yand[1], a[1], b[1]);  or o1 (yor[1], a[1], b[1]);
  and a2 (yand[2], a[2], b[2]);  or o2 (yor[2], a[2], b[2]);
  and a3 (yand[3], a[3], b[3]);  or o3 (yor[3], a[3], b[3]);
  addsub4_gl as (.a(a), .b(b), .m(op[0]), .s(ysum), .cout(c_as), .v(v_as));
  mux4_gl m0 (.d({ysum[0], ysum[0], yor[0], yand[0]}), .s(op), .y(y[0]));
  mux4_gl m1 (.d({ysum[1], ysum[1], yor[1], yand[1]}), .s(op), .y(y[1]));
  mux4_gl m2 (.d({ysum[2], ysum[2], yor[2], yand[2]}), .s(op), .y(y[2]));
  mux4_gl m3 (.d({ysum[3], ysum[3], yor[3], yand[3]}), .s(op), .y(y[3]));
  and fc (cout, c_as, op[1]);
  and fv (v, v_as, op[1]);
  nor fz (zero, y[0], y[1], y[2], y[3]);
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

// --- Source: G2_accumulator.v ---
// G2 - Capstone: a 4-bit accumulator datapath, the core of a simple CPU
//      every rising clock edge with en = 1:  acc <= acc OP din   (op as in alu4_gl: 00 AND, 01 OR, 10 ADD, 11 SUB)
//      the ALU flags are combinational outputs of the current operation
//      uses alu4_gl (C12) and reg4_gl (E1)
module acc4_gl (input [3:0] din, input [1:0] op, input en, clk, clrn,
                output [3:0] acc, output cout, v, zero);
  wire [3:0] alu_y;
  alu4_gl  alu (.a(acc), .b(din), .op(op), .y(alu_y), .cout(cout), .v(v), .zero(zero));
  reg4_gl  r   (.din(alu_y), .load(en), .clk(clk), .clrn(clrn), .q(acc));
endmodule
