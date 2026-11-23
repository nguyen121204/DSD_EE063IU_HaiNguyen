// DSD Lab 3 Homework (Midterm HW) - Exercise A1
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
`timescale 1ns/1ps

// --- Source: A1_gates3.v ---
// A1 - All basic gates with three inputs (built-in primitives)
module gates3_gl (input a, b, c,
                  output y_and, y_or, y_nand, y_nor, y_xor, y_xnor, y_not, y_buf);
  and  g1 (y_and,  a, b, c);
  or   g2 (y_or,   a, b, c);
  nand g3 (y_nand, a, b, c);
  nor  g4 (y_nor,  a, b, c);
  xor  g5 (y_xor,  a, b, c);
  xnor g6 (y_xnor, a, b, c);
  not  g7 (y_not,  a);
  buf  g8 (y_buf,  a);
endmodule
