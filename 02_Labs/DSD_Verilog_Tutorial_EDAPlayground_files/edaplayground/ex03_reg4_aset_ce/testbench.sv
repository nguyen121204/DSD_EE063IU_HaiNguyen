`timescale 1ns/1ps
module tb;
  reg        clk = 0, ce = 1, pre = 0;
  reg  [3:0] d = 4'h0;
  wire [3:0] q_gate, q_df, q_bh;
  integer err = 0;

  reg4_aset_ce_gate     u_gate (.clk(clk), .d(d), .ce(ce), .pre(pre), .q(q_gate));
  reg4_aset_ce_dataflow u_df   (.clk(clk), .d(d), .ce(ce), .pre(pre), .q(q_df));
  reg4_aset_ce_behav    u_bh   (.clk(clk), .d(d), .ce(ce), .pre(pre), .q(q_bh));

  always #10 clk = ~clk;

  task check(input [8*6:1] why);
    begin
      if (q_gate !== q_bh || q_df !== q_bh) err = err + 1;
      $display("%t | %s pre=%b ce=%b d=%h | q_gate=%h q_df=%h q_bh=%h | %s",
               $time, why, pre, ce, d, q_gate, q_df, q_bh,
               (q_gate === q_bh && q_df === q_bh) ? "OK" : "MISMATCH");
    end
  endtask

  always @(posedge clk) begin #8; check(" clk "); end

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    @(negedge clk) d = 4'hA;
    @(negedge clk) d = 4'h5;
    @(negedge clk) begin ce = 0; d = 4'h3; end   // hold 5
    #3 pre = 1; #4 check("async");                // set without a clock edge
    #6 pre = 0;
    @(negedge clk) begin ce = 1; d = 4'hC; end
    @(negedge clk) d = 4'h9;
    @(negedge clk);
    $display("RESULT: %0d mismatches -> %s", err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
