`timescale 1ns/1ps
module tb;
  reg [2:0] a;  reg en;
  wire [7:0] y1, y2, y3;
  wire [7:0] exp = en ? (8'b1 << a) : 8'b0;
  integer k, err = 0;
  dec3to8_str u1(a, en, y1);
  dec3to8_df  u2(a, en, y2);
  dec3to8_beh u3(a, en, y3);
  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display(" en a | y_str     y_df      y_beh    | check");
    for (k = 0; k < 16; k = k + 1) begin
      {en, a} = k; #10;
      $display(" %b  %0d | %b  %b  %b | %s", en, a, y1, y2, y3,
               (y1==exp && y2==exp && y3==exp) ? "PASS" : "FAIL");
      if (y1!=exp || y2!=exp || y3!=exp) err = err + 1;
    end
    $display("Errors = %0d", err);
    $finish;
  end
endmodule
