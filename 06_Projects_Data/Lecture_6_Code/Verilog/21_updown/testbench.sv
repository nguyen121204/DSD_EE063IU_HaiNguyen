`timescale 1ns/1ps
module tb;
  reg clk = 0, rst = 1, en = 0, up = 1;
  wire [3:0] q1, q2, q3;
  reg  [3:0] exp = 0;
  integer n, err = 0;
  updown_str u1(clk, rst, en, up, q1);
  updown_df  u2(clk, rst, en, up, q2);
  updown_beh u3(clk, rst, en, up, q3);
  always #5 clk = ~clk;
  always @(posedge clk or posedge rst)            // reference model
    if (rst) exp <= 0; else if (en) exp <= up ? exp + 1 : exp - 1;
  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display(" time en up | q(str) q(df) q(beh) | check");
    #12 rst = 0;
    for (n = 0; n < 30; n = n + 1) begin
      @(negedge clk); #2
      en = (n != 6 && n != 7);                     // pause twice
      up = (n < 20);                               // count up, then down
      @(posedge clk); #1
      $display("%4d   %b  %b |  %2d     %2d    %2d   | %s", $time, en, up, q1, q2, q3,
               (q1==exp && q2==exp && q3==exp) ? "PASS" : "FAIL");
      if (q1!==exp || q2!==exp || q3!==exp) err = err + 1;
    end
    $display("Errors = %0d", err);
    $finish;
  end
endmodule
