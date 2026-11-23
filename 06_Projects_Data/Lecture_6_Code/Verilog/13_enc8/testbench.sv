`timescale 1ns/1ps
module tb;
  reg [7:0] d;
  wire [2:0] y1, y2, y3;
  integer k, err = 0;
  enc8_str u1(d, y1);
  enc8_df  u2(d, y2);
  enc8_beh u3(d, y3);
  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("  d[7:0]  | y_str y_df y_beh | check");
    for (k = 0; k < 8; k = k + 1) begin
      d = 8'b1 << k; #10;
      $display(" %b |  %b   %b   %b  | %s", d, y1, y2, y3,
               (y1==k && y2==k && y3==k) ? "PASS" : "FAIL");
      if (y1!=k || y2!=k || y3!=k) err = err + 1;
    end
    $display("Errors = %0d", err);
    $finish;
  end
endmodule
