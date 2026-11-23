// DSD Lab 3 Homework (Midterm HW) - Exercise A3
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
`timescale 1ns/1ps

// --- Source: A3_nor_universal.v ---
// A3 - NOR is also universal: NOT, OR, AND, NAND and XNOR built from 2-input NOR gates only
module nor_universal (input a, b,
                      output y_not, y_or, y_and, y_nand, y_xnor);
  wire n_ab, na, nb, x1, x2;
  nor g1 (y_not, a, a);
  nor g2 (n_ab, a, b);                // (a + b)'
  nor g3 (y_or, n_ab, n_ab);          // OR
  nor g4 (na, a, a);
  nor g5 (nb, b, b);
  nor g6 (y_and, na, nb);             // AND = (a' + b')'
  nor g7 (y_nand, y_and, y_and);      // NAND
  nor g8 (x1, a, n_ab);               // XNOR with 4 NOR gates
  nor g9 (x2, b, n_ab);
  nor g10(y_xnor, x1, x2);
endmodule
