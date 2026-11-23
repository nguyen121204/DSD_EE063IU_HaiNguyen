`timescale 1ns/1ps
module tb;
  reg [3:0] d;                          // {d3, d2, d1, d0}
  wire [2:0] ys, yd, yb;                // {y1, y0, v}
  reg  [2:0] exp;
  integer k, err = 0;
  prienc4_str u1(d[0], d[1], d[2], d[3], ys[2], ys[1], ys[0]);
  prienc4_df  u2(d[0], d[1], d[2], d[3], yd[2], yd[1], yd[0]);
  prienc4_beh u3(d[0], d[1], d[2], d[3], yb[2], yb[1], yb[0]);
  always @(*) exp = d[3] ? 3'b111 : d[2] ? 3'b101 : d[1] ? 3'b011 : d[0] ? 3'b001 : 3'b000;
  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display(" d3 d2 d1 d0 | y1 y0 v (str) (df) (beh) | check");
    for (k = 0; k < 16; k = k + 1) begin
      d = k; #10;
      $display("  %b  %b  %b  %b |   %b      %b    %b   | %s", d[3], d[2], d[1], d[0],
               ys, yd, yb, (ys==exp && yd==exp && yb==exp) ? "PASS" : "FAIL");
      if (ys!=exp || yd!=exp || yb!=exp) err = err + 1;
    end
    $display("Errors = %0d", err);
    $finish;
  end
endmodule
