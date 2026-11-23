`timescale 1ns/1ps
module tb;
  reg i0, i1, s;
  wire y1, y2, y3;
  wire exp = s ? i1 : i0;
  integer i, err = 0;
  mux2_str u1(i0, i1, s, y1);
  mux2_df  u2(i0, i1, s, y2);
  mux2_beh u3(i0, i1, s, y3);
  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display(" s i1 i0 | y_str y_df y_beh | check");
    for (i = 0; i < 8; i = i + 1) begin
      {s, i1, i0} = i; #10;
      $display(" %b  %b  %b |   %b    %b    %b   | %s", s, i1, i0, y1, y2, y3,
               (y1==exp && y2==exp && y3==exp) ? "PASS" : "FAIL");
      if (y1!=exp || y2!=exp || y3!=exp) err = err + 1;
    end
    $display("Errors = %0d", err);
    $finish;
  end
endmodule
