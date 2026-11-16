`timescale 1ns/1ps
module test_shift;
  reg clk = 0, ce = 1, si = 1;
  reg [7:0] tmp;
  always #10 clk = ~clk;
  always @(negedge clk) begin
    $display("BEFORE: tmp = %b", tmp);
    if (ce) begin
      tmp <= tmp << 1;
      tmp[0] <= si;
    end
  end
  always @(negedge clk) begin
    #1;
    $display("AFTER : tmp = %b", tmp);
  end
  initial begin
    #45;
    $finish;
  end
endmodule
