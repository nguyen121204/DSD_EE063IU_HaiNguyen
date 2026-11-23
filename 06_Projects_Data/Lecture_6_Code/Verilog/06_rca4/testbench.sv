`timescale 1ns/1ps
module tb;
  reg [3:0] a, b;  reg cin;
  wire [3:0] s1, s2, s3;  wire c1, c2, c3;
  integer i, err = 0;
  rca4_str u1(a, b, cin, s1, c1);
  rca4_df  u2(a, b, cin, s2, c2);
  rca4_beh u3(a, b, cin, s3, c3);
  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    for (i = 0; i < 512; i = i + 1) begin           // all 2^9 combinations
      {cin, a, b} = i; #1;
      if ({c1,s1}!=a+b+cin || {c2,s2}!=a+b+cin || {c3,s3}!=a+b+cin) err = err + 1;
    end
    $display("   a    b  cin |  str   df  beh");
    a = 4'd5;  b = 4'd3;  cin = 0; #10 $display("%4d %4d   %b  | %4d %4d %4d", a, b, cin, {c1,s1}, {c2,s2}, {c3,s3});
    a = 4'd9;  b = 4'd7;  cin = 1; #10 $display("%4d %4d   %b  | %4d %4d %4d", a, b, cin, {c1,s1}, {c2,s2}, {c3,s3});
    a = 4'd15; b = 4'd15; cin = 1; #10 $display("%4d %4d   %b  | %4d %4d %4d", a, b, cin, {c1,s1}, {c2,s2}, {c3,s3});
    a = 4'd12; b = 4'd2;  cin = 0; #10 $display("%4d %4d   %b  | %4d %4d %4d", a, b, cin, {c1,s1}, {c2,s2}, {c3,s3});
    $display("Exhaustive test of 512 cases: Errors = %0d", err);
    $finish;
  end
endmodule
