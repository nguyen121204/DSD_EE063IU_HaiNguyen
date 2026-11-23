`timescale 1ns/1ps
module tb;
  reg a1, a0;
  wire [3:0] ds, dd, db;                // {d3, d2, d1, d0}
  wire [3:0] exp = 4'b0001 << {a1, a0};
  integer k, err = 0;
  dec2to4_str u1(a1, a0, ds[0], ds[1], ds[2], ds[3]);
  dec2to4_df  u2(a1, a0, dd[0], dd[1], dd[2], dd[3]);
  dec2to4_beh u3(a1, a0, db[0], db[1], db[2], db[3]);
  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display(" a1 a0 | str d3..d0 | df d3..d0 | beh d3..d0 | check");
    for (k = 0; k < 4; k = k + 1) begin
      {a1, a0} = k; #10;
      $display("  %b  %b |    %b   |   %b   |    %b    | %s", a1, a0, ds, dd, db,
               (ds==exp && dd==exp && db==exp) ? "PASS" : "FAIL");
      if (ds!=exp || dd!=exp || db!=exp) err = err + 1;
    end
    $display("Errors = %0d", err);
    $finish;
  end
endmodule
