`timescale 1ns/1ps
// Exercise 3: Full Adder | Student Name: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module full_adder(input a, b, cin, output sum, cout);
  assign sum = a ^ b ^ cin;
  assign cout = (a & b) | (cin & (a ^ b));
endmodule
