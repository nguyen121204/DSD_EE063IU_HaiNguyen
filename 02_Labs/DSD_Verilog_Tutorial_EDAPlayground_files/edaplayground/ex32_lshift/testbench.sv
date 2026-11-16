`timescale 1ns/1ps
module tb;
  reg  [7:0] di;
  reg  [1:0] sel;
  wire [7:0] so_gate, so_df, so_bh;
  integer    k, err = 0;

  lshift_gate     u_gate (.di(di), .sel(sel), .so(so_gate));
  lshift_dataflow u_df   (.di(di), .sel(sel), .so(so_df));
  lshift_behav    u_bh   (.di(di), .sel(sel), .so(so_bh));

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    for (k = 0; k < 1024; k = k + 1) begin        // exhaustive: 256 x 4
      {di, sel} = k; #1;
      if (so_gate !== (di << sel) || so_df !== (di << sel) || so_bh !== (di << sel))
        err = err + 1;
    end
    $display("Exhaustive check of 1024 combinations: %0d errors", err);
    $display("  time | di       sel | so_gate  so_df    so_bh    | check");
    for (k = 0; k < 8; k = k + 1) begin
      di = (k < 4) ? 8'b1011_0111 : 8'b0000_0011; sel = k[1:0]; #10;
      $display("%t | %b %b  | %b %b %b | %s", $time, di, sel, so_gate, so_df, so_bh,
               (so_gate === so_bh && so_df === so_bh) ? "OK" : "MISMATCH");
    end
    $display("RESULT: %0d mismatches -> %s", err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
