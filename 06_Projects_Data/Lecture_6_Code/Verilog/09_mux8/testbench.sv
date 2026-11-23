`timescale 1ns/1ps
module tb;
  reg [7:0] i;  reg [2:0] s;
  wire y1, y2, y3;
  integer k, err = 0;
  mux8_str u1(i, s, y1);
  mux8_df  u2(i, s, y2);
  mux8_beh u3(i, s, y3);
  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    for (k = 0; k < 2048; k = k + 1) begin            // all 2^11 cases
      {s, i} = k; #1;
      if (y1!==i[s] || y2!==i[s] || y3!==i[s]) err = err + 1;
    end
    i = 8'b1100_1010;
    $display("  s  | i = %b | y_str y_df y_beh", i);
    for (k = 0; k < 8; k = k + 1) begin
      s = k; #10;
      $display("  %0d  |              |   %b    %b    %b", s, y1, y2, y3);
    end
    $display("Exhaustive test of 2048 cases: Errors = %0d", err);
    $finish;
  end
endmodule
