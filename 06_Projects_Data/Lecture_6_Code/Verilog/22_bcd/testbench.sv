`timescale 1ns/1ps
module tb;
  reg clk = 0, rst = 1;
  wire [3:0] q1, q2, q3;
  wire tc1, tc2, tc3;
  reg  [3:0] exp = 0;
  integer n, err = 0;
  bcd_str u1(clk, rst, q1, tc1);
  bcd_df  u2(clk, rst, q2, tc2);
  bcd_beh u3(clk, rst, q3, tc3);
  always #5 clk = ~clk;
  always @(posedge clk or posedge rst)            // reference model
    if (rst) exp <= 0; else exp <= (exp == 9) ? 0 : exp + 1;
  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display(" time | q(str) q(df) q(beh) | tc | check");
    #12 rst = 0;
    for (n = 0; n < 22; n = n + 1) begin
      @(posedge clk); #1
      $display("%4d |   %0d      %0d     %0d    | %b  | %s", $time, q1, q2, q3, tc3,
               (q1==exp && q2==exp && q3==exp && tc1==(exp==9) && tc2==(exp==9) && tc3==(exp==9)) ? "PASS" : "FAIL");
      if (q1!==exp || q2!==exp || q3!==exp || tc1!==(exp==9)) err = err + 1;
    end
    $display("Errors = %0d", err);
    $finish;
  end
endmodule
