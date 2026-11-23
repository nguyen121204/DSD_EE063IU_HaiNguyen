`timescale 1ns/1ps
module tb;
  reg a, b;
  wire d1, b1, d2, b2, d3, b3;
  wire [1:0] exp = {1'b0, a} - {1'b0, b};     // {borrow, diff}
  integer i, err = 0;
  half_sub_str u1(a, b, d1, b1);
  half_sub_df  u2(a, b, d2, b2);
  half_sub_beh u3(a, b, d3, b3);
  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display(" a b | str: bo d | df: bo d | beh: bo d | check");
    for (i = 0; i < 4; i = i + 1) begin
      {a, b} = i; #10;
      $display(" %b %b |       %b %b |      %b %b |       %b %b | %s", a, b,
               b1, d1, b2, d2, b3, d3,
               ({b1,d1}==exp && {b2,d2}==exp && {b3,d3}==exp) ? "PASS" : "FAIL");
      if ({b1,d1}!=exp || {b2,d2}!=exp || {b3,d3}!=exp) err = err + 1;
    end
    $display("Errors = %0d", err);
    $finish;
  end
endmodule
