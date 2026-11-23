`timescale 1ns/1ps
module tb;
  reg a, b, cin;
  wire s1, c1, s2, c2, s3, c3;
  integer i, err = 0;
  full_adder_str u1(a, b, cin, s1, c1);
  full_adder_df  u2(a, b, cin, s2, c2);
  full_adder_beh u3(a, b, cin, s3, c3);
  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display(" a b cin | str: co s | df: co s | beh: co s | check");
    for (i = 0; i < 8; i = i + 1) begin
      {a, b, cin} = i; #10;
      $display(" %b %b  %b  |       %b %b |      %b %b |       %b %b | %s",
               a, b, cin, c1, s1, c2, s2, c3, s3,
               ({c1,s1}==a+b+cin && {c2,s2}==a+b+cin && {c3,s3}==a+b+cin) ? "PASS" : "FAIL");
      if ({c1,s1}!=a+b+cin || {c2,s2}!=a+b+cin || {c3,s3}!=a+b+cin) err = err + 1;
    end
    $display("Errors = %0d", err);
    $finish;
  end
endmodule
