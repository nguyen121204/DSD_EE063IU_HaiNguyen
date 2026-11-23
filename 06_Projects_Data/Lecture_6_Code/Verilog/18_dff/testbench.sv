`timescale 1ns/1ps
module tb;
  reg clk = 0, rst = 1;
  reg d = 0;
  reg [11:0] pat = 12'b1101_0011_1010;
  wire q1, q2, q3, qn1, qn2, qn3;
  reg  exp = 0;
  integer n, err = 0;
  dff_str u1(d, clk, rst, q1, qn1);
  dff_df  u2(d, clk, rst, q2, qn2);
  dff_beh u3(d, clk, rst, q3, qn3);
  always #5 clk = ~clk;                       // 10 ns clock period
  always @(posedge clk or posedge rst)        // reference model
    if (rst) exp <= 0; else exp <= d;
  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display(" time  d | q(str) q(df) q(beh) | expected | check");
    #12 rst = 0;                              // release reset
    for (n = 0; n < 12; n = n + 1) begin
      @(negedge clk); #2 d = pat[11 - n];                   // change inputs while clk = 0
      @(posedge clk); #1
      $display("%4d  %b |   %b      %b     %b    |    %b     | %s", $time, d,
               q1, q2, q3, exp, (q1===exp && q2===exp && q3===exp) ? "PASS" : "FAIL");
      if (q1!==exp || q2!==exp || q3!==exp || qn1!==~exp || qn2!==~exp || qn3!==~exp) err = err + 1;
    end
    $display("Errors = %0d", err);
    $finish;
  end
endmodule
