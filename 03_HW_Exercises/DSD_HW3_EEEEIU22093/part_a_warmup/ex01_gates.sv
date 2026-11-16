`timescale 1ns/1ps
// Exercise 1: Logic Gates | Student Name: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module gates_ex1(input a, b, output y_and, y_or, y_not, y_nand, y_nor, y_xor, y_xnor);
  and  (y_and, a, b);
  or   (y_or, a, b);
  not  (y_not, a);
  nand (y_nand, a, b);
  nor  (y_nor, a, b);
  xor  (y_xor, a, b);
  xnor (y_xnor, a, b);
endmodule
