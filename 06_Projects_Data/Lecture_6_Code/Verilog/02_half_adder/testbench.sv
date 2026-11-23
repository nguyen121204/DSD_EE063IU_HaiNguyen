`timescale 1ns/1ps
module tb;
  reg a, b;
  wire s1, c1, s2, c2, s3, c3;
  integer i, err = 0;
  half_adder_str u1(a, b, s1, c1);
  half_adder_df  u2(a, b, s2, c2);
  half_adder_beh u3(a, b, s3, c3);
  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display(" a b | str: c s | df: c s | beh: c s | check");
    for (i = 0; i < 4; i = i + 1) begin
      {a, b} = i; #10;
      $display(" %b %b |      %b %b |     %b %b |      %b %b | %s", a, b,
               c1, s1, c2, s2, c3, s3,
               ({c1,s1}==a+b && {c2,s2}==a+b && {c3,s3}==a+b) ? "PASS" : "FAIL");
      if ({c1,s1}!=a+b || {c2,s2}!=a+b || {c3,s3}!=a+b) err = err + 1;
    end
    $display("Errors = %0d", err);
    $finish;
  end
endmodule
