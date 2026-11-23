`timescale 1ns/1ps
module tb;
  reg a, b;
  wire [6:0] ys, yd, yb;            // {and,or,not,nand,nor,xor,xnor}
  integer i, err = 0;
  gates_str u1(a, b, ys[6], ys[5], ys[4], ys[3], ys[2], ys[1], ys[0]);
  gates_df  u2(a, b, yd[6], yd[5], yd[4], yd[3], yd[2], yd[1], yd[0]);
  gates_beh u3(a, b, yb[6], yb[5], yb[4], yb[3], yb[2], yb[1], yb[0]);
  wire [6:0] exp = {a&b, a|b, ~a, ~(a&b), ~(a|b), a^b, ~(a^b)};
  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display(" a b | AND OR NOT NAND NOR XOR XNOR | check");
    for (i = 0; i < 4; i = i + 1) begin
      {a, b} = i; #10;
      $display(" %b %b |  %b   %b   %b   %b    %b   %b    %b  | %s", a, b,
        ys[6], ys[5], ys[4], ys[3], ys[2], ys[1], ys[0],
        (ys == exp && yd == exp && yb == exp) ? "PASS" : "FAIL");
      if (ys != exp || yd != exp || yb != exp) err = err + 1;
    end
    $display("Errors = %0d", err);
    $finish;
  end
endmodule
