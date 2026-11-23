`timescale 1ns/1ps
module tb;
  reg clk = 0, rst = 1;
  reg j = 0, k = 0;
  reg [23:0] pat = 24'b10_00_11_11_01_00_11_10_00_01_11_11;
  wire q1, q2, q3, qn1, qn2, qn3;
  reg  exp = 0;
  integer n, err = 0;
  jkff_str u1(j, k, clk, rst, q1, qn1);
  jkff_df  u2(j, k, clk, rst, q2, qn2);
  jkff_beh u3(j, k, clk, rst, q3, qn3);
  always #5 clk = ~clk;                       // 10 ns clock period
  always @(posedge clk or posedge rst)        // reference model
    if (rst) exp <= 0; else exp <= (j & ~exp) | (~k & exp);
  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display(" time  j k | q(str) q(df) q(beh) | expected | check");
    #12 rst = 0;                              // release reset
    for (n = 0; n < 12; n = n + 1) begin
      @(negedge clk); #2 {j, k} = pat[23 - 2*n -: 2];                   // change inputs while clk = 0
      @(posedge clk); #1
      $display("%4d  %b %b |   %b      %b     %b    |    %b     | %s", $time, j, k,
               q1, q2, q3, exp, (q1===exp && q2===exp && q3===exp) ? "PASS" : "FAIL");
      if (q1!==exp || q2!==exp || q3!==exp || qn1!==~exp || qn2!==~exp || qn3!==~exp) err = err + 1;
    end
    $display("Errors = %0d", err);
    $finish;
  end
endmodule
