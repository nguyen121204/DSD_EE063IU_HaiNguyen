`timescale 1ns/1ps
module tb;
  reg clk = 0, sload = 1;
  wire [3:0] q_gate, q_df, q_bh;
  integer err = 0;

  cnt_sload_gate     u_gate (.clk(clk), .sload(sload), .q(q_gate));
  cnt_sload_dataflow u_df   (.clk(clk), .sload(sload), .q(q_df));
  cnt_sload_behav    u_bh   (.clk(clk), .sload(sload), .q(q_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      if (q_gate !== q_bh || q_df !== q_bh) err = err + 1;
      $display("%t | %s sload=%b | q_gate=%2d q_df=%2d q_bh=%2d | %s", $time, why, sload,
               q_gate, q_df, q_bh, (q_gate === q_bh && q_df === q_bh) ? "OK" : "MISMATCH");
    end
  endtask

  always @(posedge clk) begin #8; check(" clk "); end

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    @(negedge clk) sload = 0;             // Q = 10 after first edge
    repeat (8) @(negedge clk);            // 11..15, 0, 1, 2
    sload = 1;                            // reload constant
    @(negedge clk) sload = 0;
    repeat (3) @(negedge clk);
    $display("RESULT: %0d mismatches -> %s", err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
