// DSD Lab 3 Homework (Midterm HW) - Exercise C7
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
`timescale 1ns/1ps

// --- Source: C6_decoders.v ---
// C6 - Decoders with enable: 2:4, 3:8 (book Example 3.3, Table 2.7) and 4:16 built from two 3:8
module dec2to4_gl (input [1:0] a, input en, output [3:0] y);
  wire a0n, a1n;
  not n0 (a0n, a[0]);
  not n1 (a1n, a[1]);
  and g0 (y[0], en, a1n,  a0n);
  and g1 (y[1], en, a1n,  a[0]);
  and g2 (y[2], en, a[1], a0n);
  and g3 (y[3], en, a[1], a[0]);
endmodule

module dec3to8_gl (input [2:0] a, input en, output [7:0] y);
  wire [2:0] an;
  not n0 (an[0], a[0]);
  not n1 (an[1], a[1]);
  not n2 (an[2], a[2]);
  and g0 (y[0], en, an[2], an[1], an[0]);
  and g1 (y[1], en, an[2], an[1], a[0]);
  and g2 (y[2], en, an[2], a[1],  an[0]);
  and g3 (y[3], en, an[2], a[1],  a[0]);
  and g4 (y[4], en, a[2],  an[1], an[0]);
  and g5 (y[5], en, a[2],  an[1], a[0]);
  and g6 (y[6], en, a[2],  a[1],  an[0]);
  and g7 (y[7], en, a[2],  a[1],  a[0]);
endmodule

module dec4to16_gl (input [3:0] a, input en, output [15:0] y);
  wire a3n, en_lo, en_hi;
  not n3 (a3n, a[3]);
  and e0 (en_lo, en, a3n);
  and e1 (en_hi, en, a[3]);
  dec3to8_gl lo (.a(a[2:0]), .en(en_lo), .y(y[7:0]));
  dec3to8_gl hi (.a(a[2:0]), .en(en_hi), .y(y[15:8]));
endmodule

// --- Source: C7_fa_decoder.v ---
// C7 - Full adder from a 3:8 decoder and two OR gates (book Example 2.15: a decoder generates all minterms)
//      s = sum m(1, 2, 4, 7), cout = sum m(3, 5, 6, 7) with the minterm index {a, b, cin}
module fa_dec_gl (input a, b, cin, output s, cout);
  wire [7:0] m;
  dec3to8_gl d (.a({a, b, cin}), .en(1'b1), .y(m));
  or o1 (s,    m[1], m[2], m[4], m[7]);
  or o2 (cout, m[3], m[5], m[6], m[7]);
endmodule
