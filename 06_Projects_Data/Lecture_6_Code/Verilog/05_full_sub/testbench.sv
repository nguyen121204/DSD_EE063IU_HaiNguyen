`timescale 1ns/1ps
module tb;
  reg a, b, bin;
  wire d1, o1, d2, o2, d3, o3;
  wire [1:0] exp = {1'b0, a} - {1'b0, b} - {1'b0, bin};   // {bout, diff}
  integer i, err = 0;
  full_sub_str u1(a, b, bin, d1, o1);
  full_sub_df  u2(a, b, bin, d2, o2);
  full_sub_beh u3(a, b, bin, d3, o3);
  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display(" a b bin | str: bo d | df: bo d | beh: bo d | check");
    for (i = 0; i < 8; i = i + 1) begin
      {a, b, bin} = i; #10;
      $display(" %b %b  %b  |       %b %b |      %b %b |       %b %b | %s",
               a, b, bin, o1, d1, o2, d2, o3, d3,
               ({o1,d1}==exp && {o2,d2}==exp && {o3,d3}==exp) ? "PASS" : "FAIL");
      if ({o1,d1}!=exp || {o2,d2}!=exp || {o3,d3}!=exp) err = err + 1;
    end
    $display("Errors = %0d", err);
    $finish;
  end
endmodule
