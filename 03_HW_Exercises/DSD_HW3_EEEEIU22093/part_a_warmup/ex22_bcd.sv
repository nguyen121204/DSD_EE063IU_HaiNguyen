`timescale 1ns/1ps
// Exercise 22: BCD Counter | Student Name: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module bcd_ex22(input clk, rst, output reg [3:0] q, output tc);
  always @(posedge clk or posedge rst) begin
    if (rst) q <= 4'd0;
    else if (q == 4'd9) q <= 4'd0;
    else q <= q + 4'd1;
  end
  assign tc = (q == 4'd9);
endmodule
