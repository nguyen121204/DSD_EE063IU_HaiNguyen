// DSD Lab 3 Homework (Midterm HW) - Exercise A2
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
`timescale 1ns/1ps

// --- Source: A2_nand_universal.v ---
// A2 - NAND is a universal gate: NOT, AND, OR, NOR and XOR built from 2-input NAND gates only
module nand_universal (input a, b,
                       output y_not, y_and, y_or, y_nor, y_xor);
  wire n_ab, na, nb, n_or, x1, x2;
  nand g1 (y_not, a, a);              // NOT a
  nand g2 (n_ab, a, b);               // (ab)'
  nand g3 (y_and, n_ab, n_ab);        // AND = ((ab)')'
  nand g4 (na, a, a);
  nand g5 (nb, b, b);
  nand g6 (y_or, na, nb);             // OR  = (a'b')' = a + b
  nand g7 (y_nor, y_or, y_or);        // NOR = (a + b)'
  nand g8 (x1, a, n_ab);              // XOR with 4 NAND gates
  nand g9 (x2, b, n_ab);
  nand g10(y_xor, x1, x2);
endmodule
