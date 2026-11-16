`timescale 1ns/1ps
// Exercise 8: 4:1 Multiplexer | Student Name: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module mux4_ex8(input [3:0] d, input [1:0] sel, output y);
  assign y = sel[1] ? (sel[0] ? d[3] : d[2]) : (sel[0] ? d[1] : d[0]);
endmodule
