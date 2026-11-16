`timescale 1ns/1ps
module tb;
  reg clk = 0, sload = 1;
  wire [3:0] q_gate, q_df, q_bh;
  integer err = 0;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";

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
    $dumpfile("dump.vcd");
    $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 12 | 4-bit Up Counter with sync load constant");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    $display("  time | event sload | gate / dataflow / behavioral | check");
    @(negedge clk);
    sload = 0;             // Q = 10 after first edge
    repeat (8) begin
      @(negedge clk);      // 11..15, 0, 1, 2
    end
    sload = 1;             // reload constant
    @(negedge clk);
    sload = 0;
    repeat (3) begin
      @(negedge clk);
    end
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 12: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 12: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
