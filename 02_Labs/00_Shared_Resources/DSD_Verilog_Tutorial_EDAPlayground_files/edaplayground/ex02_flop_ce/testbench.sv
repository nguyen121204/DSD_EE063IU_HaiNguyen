`timescale 1ns/1ps
module tb;
  reg  clk = 0, d = 0, ce = 1;
  wire q_gate, q_df, q_bh;
  integer err = 0;

  flop_ce_gate     u_gate (.clk(clk), .d(d), .ce(ce), .q(q_gate));
  flop_ce_dataflow u_df   (.clk(clk), .d(d), .ce(ce), .q(q_df));
  flop_ce_behav    u_bh   (.clk(clk), .d(d), .ce(ce), .q(q_bh));

  always #10 clk = ~clk;

  always @(posedge clk) begin
    #8;
    if (q_gate !== q_bh || q_df !== q_bh) err = err + 1;
    $display("%t | ce=%b d=%b | q_gate=%b q_df=%b q_bh=%b | %s", $time,
             ce, d, q_gate, q_df, q_bh,
             (q_gate === q_bh && q_df === q_bh) ? "OK" : "MISMATCH");
  end

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("  time | inputs   | gate / dataflow / behavioral | check");
    @(negedge clk) d = 1;
    @(negedge clk) begin ce = 0; d = 0; end     // hold 1 although d = 0
    @(negedge clk) d = 1;
    @(negedge clk) d = 0;
    @(negedge clk) ce = 1;                      // now load 0
    @(negedge clk) d = 1;
    @(negedge clk) ce = 0;
    @(negedge clk);
    $display("RESULT: %0d mismatches -> %s", err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
