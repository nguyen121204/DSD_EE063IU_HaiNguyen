`timescale 1ns/1ps
module tb;
  reg d, s1, s0;
  wire [3:0] ys, yd, yb;                 // {y3, y2, y1, y0}
  wire [3:0] exp = {3'b000, d} << {s1, s0};
  integer i, err = 0;
  demux4_str u1(d, s1, s0, ys[0], ys[1], ys[2], ys[3]);
  demux4_df  u2(d, s1, s0, yd[0], yd[1], yd[2], yd[3]);
  demux4_beh u3(d, s1, s0, yb[0], yb[1], yb[2], yb[3]);
  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display(" d s1 s0 | str y3..y0 | df y3..y0 | beh y3..y0 | check");
    for (i = 0; i < 8; i = i + 1) begin
      {d, s1, s0} = i; #10;
      $display(" %b  %b  %b |    %b   |   %b   |    %b    | %s", d, s1, s0,
               ys, yd, yb, (ys==exp && yd==exp && yb==exp) ? "PASS" : "FAIL");
      if (ys!=exp || yd!=exp || yb!=exp) err = err + 1;
    end
    $display("Errors = %0d", err);
    $finish;
  end
endmodule
