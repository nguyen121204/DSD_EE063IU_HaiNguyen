// DSD Lab 3 Homework (Midterm HW) - Exercise B3
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
`timescale 1ns/1ps

// --- Source: B3_fa_nand9.v ---
// B3 - Full adder with nine 2-input NAND gates
module fa_nand9 (input a, b, cin, output s, cout);
  wire n1, n2, n3, x, n4, n5, n6;
  nand g1 (n1, a, b);
  nand g2 (n2, a, n1);
  nand g3 (n3, b, n1);
  nand g4 (x, n2, n3);       // x = a ^ b
  nand g5 (n4, x, cin);
  nand g6 (n5, x, n4);
  nand g7 (n6, cin, n4);
  nand g8 (s, n5, n6);       // s = x ^ cin
  nand g9 (cout, n1, n4);    // cout = ab + x cin
endmodule
