`timescale 1ns/1ps
module tb;
  reg  [2:0] sel;
  wire [7:0] res_gate, res_df, res_bh;
  integer    k, err = 0;

  dec8_dc_gate     u_gate (.sel(sel), .res(res_gate));
  dec8_dc_dataflow u_df   (.sel(sel), .res(res_df));
  dec8_dc_behav    u_bh   (.sel(sel), .res(res_bh));

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("  time | sel | res_gate res_df   res_bh   | check");
    for (k = 0; k < 8; k = k + 1) begin
      sel = k; #10;
      if (k < 6) begin
        if (res_gate !== res_bh || res_df !== res_bh) err = err + 1;
        $display("%t | %b | %b %b %b | %s", $time, sel, res_gate, res_df, res_bh,
                 (res_gate === res_bh && res_df === res_bh) ? "OK" : "MISMATCH");
      end else
        $display("%t | %b | %b %b %b | don't care (not compared)", $time, sel,
                 res_gate, res_df, res_bh);
    end
    $display("RESULT: %0d mismatches -> %s", err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
