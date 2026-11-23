`timescale 1ns/1ps
module tb;
  reg d;  reg [2:0] s;
  wire [7:0] y1, y2, y3;
  wire [7:0] exp = {7'b0, d} << s;
  integer k, err = 0;
  demux8_str u1(d, s, y1);
  demux8_df  u2(d, s, y2);
  demux8_beh u3(d, s, y3);
  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display(" d  s | y_str     y_df      y_beh    | check");
    for (k = 0; k < 16; k = k + 1) begin
      {d, s} = k; #10;
      $display(" %b  %0d | %b  %b  %b | %s", d, s, y1, y2, y3,
               (y1==exp && y2==exp && y3==exp) ? "PASS" : "FAIL");
      if (y1!=exp || y2!=exp || y3!=exp) err = err + 1;
    end
    $display("Errors = %0d", err);
    $finish;
  end
endmodule
