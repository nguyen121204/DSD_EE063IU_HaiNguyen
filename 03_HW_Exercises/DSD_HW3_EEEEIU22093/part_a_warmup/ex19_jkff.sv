`timescale 1ns/1ps
// Exercise 19: JK Flip-Flop | Student Name: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module jkff_ex19(input j, k, clk, rst, output reg q);
  always @(posedge clk or posedge rst) begin
    if (rst) q <= 1'b0;
    else case ({j, k})
      2'b00: q <= q;
      2'b01: q <= 1'b0;
      2'b10: q <= 1'b1;
      2'b11: q <= ~q;
    endcase
  end
endmodule
