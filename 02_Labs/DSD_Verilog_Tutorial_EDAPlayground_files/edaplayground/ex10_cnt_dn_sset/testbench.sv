`timescale 1ns/1ps
module tb;
  reg clk = 0, s = 1;
  wire [3:0] q_gate, q_df, q_bh;
  integer err = 0;

  cnt_dn_sset_gate     u_gate (.clk(clk), .s(s), .q(q_gate));
  cnt_dn_sset_dataflow u_df   (.clk(clk), .s(s), .q(q_df));
  cnt_dn_sset_behav    u_bh   (.clk(clk), .s(s), .q(q_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      if (q_gate !== q_bh || q_df !== q_bh) err = err + 1;
      $display("%t | %s s=%b | q_gate=%2d q_df=%2d q_bh=%2d | %s", $time, why, s,
               q_gate, q_df, q_bh, (q_gate === q_bh && q_df === q_bh) ? "OK" : "MISMATCH");
    end
  endtask

  always @(posedge clk) begin #8; check(" clk "); end

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    @(negedge clk) s = 0;                 // after the first edge Q = 15
    repeat (18) @(negedge clk);           // 15 .. 0 and wrap
    s = 1;                                // synchronous set
    @(negedge clk) s = 0;
    repeat (2) @(negedge clk);
    $display("RESULT: %0d mismatches -> %s", err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
