`timescale 1ns/1ps
module tb;
  reg [3:0] d;                          // {d3, d2, d1, d0}
  wire [1:0] ys, yd, yb;
  integer k, err = 0;
  enc4_str u1(d[0], d[1], d[2], d[3], ys[1], ys[0]);
  enc4_df  u2(d[0], d[1], d[2], d[3], yd[1], yd[0]);
  enc4_beh u3(d[0], d[1], d[2], d[3], yb[1], yb[0]);
  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display(" d3 d2 d1 d0 | str df beh | check");
    for (k = 0; k < 4; k = k + 1) begin
      d = 4'b0001 << k; #10;              // one-hot inputs only
      $display("  %b  %b  %b  %b |  %b  %b  %b  | %s", d[3], d[2], d[1], d[0],
               ys, yd, yb, (ys==k && yd==k && yb==k) ? "PASS" : "FAIL");
      if (ys!=k || yd!=k || yb!=k) err = err + 1;
    end
    $display("Errors = %0d", err);
    $finish;
  end
endmodule
