`timescale 1ns/1ps
module tb;
  reg [3:0] i;  reg s1, s0;
  wire y1, y2, y3;
  wire exp = i[{s1, s0}];
  integer k, err = 0;
  mux4_str u1(i[0], i[1], i[2], i[3], s1, s0, y1);
  mux4_df  u2(i[0], i[1], i[2], i[3], s1, s0, y2);
  mux4_beh u3(i[0], i[1], i[2], i[3], s1, s0, y3);
  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    for (k = 0; k < 64; k = k + 1) begin              // exhaustive check
      {s1, s0, i} = k; #1;
      if (y1!=exp || y2!=exp || y3!=exp) err = err + 1;
    end
    $display(" s1 s0 | i3 i2 i1 i0 | y_str y_df y_beh");
    i = 4'b1010;                                      // i3=1 i2=0 i1=1 i0=0
    for (k = 0; k < 4; k = k + 1) begin
      {s1, s0} = k; #10;
      $display("  %b  %b |  %b  %b  %b  %b |   %b    %b    %b", s1, s0,
               i[3], i[2], i[1], i[0], y1, y2, y3);
    end
    $display("Exhaustive test of 64 cases: Errors = %0d", err);
    $finish;
  end
endmodule
