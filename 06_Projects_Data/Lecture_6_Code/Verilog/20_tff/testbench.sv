`timescale 1ns/1ps
module tb;
  reg clk = 0, rst = 1;
  reg t = 0;
  wire q1, q2, q3, qn1, qn2, qn3;
  reg  exp = 0;
  integer n, err = 0;
  tff_str u1(t, clk, rst, q1, qn1);
  tff_df  u2(t, clk, rst, q2, qn2);
  tff_beh u3(t, clk, rst, q3, qn3);
  always #5 clk = ~clk;                       // 10 ns clock period
  always @(posedge clk or posedge rst)        // reference model
    if (rst) exp <= 0; else exp <= exp ^ t;
  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display(" time  t | q(str) q(df) q(beh) | expected | check");
    #12 rst = 0;                              // release reset
    for (n = 0; n < 12; n = n + 1) begin
      @(negedge clk); #2 t = (n < 2) ? 0 : (n % 5 != 4);                   // change inputs while clk = 0
      @(posedge clk); #1
      $display("%4d  %b |   %b      %b     %b    |    %b     | %s", $time, t,
               q1, q2, q3, exp, (q1===exp && q2===exp && q3===exp) ? "PASS" : "FAIL");
      if (q1!==exp || q2!==exp || q3!==exp || qn1!==~exp || qn2!==~exp || qn3!==~exp) err = err + 1;
    end
    $display("Errors = %0d", err);
    $finish;
  end
endmodule
