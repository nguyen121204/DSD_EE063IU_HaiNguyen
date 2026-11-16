`timescale 1ns/1ps
// Exercise 16: 3:8 Decoder | Student Name: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module dec38_ex16(input [2:0] a, input en, output [7:0] y);
  assign y = en ? (8'b1 << a) : 8'b0;
endmodule
