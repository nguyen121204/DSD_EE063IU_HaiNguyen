// ============================================================================
//  DSD Homework 5 - Example 1: D flip-flop with positive-edge clock and
//  synchronous set.  Testbench for the three models (gate / data-flow / behav)
// ============================================================================
// ======================= STUDENT IDENTIFICATION (EDIT) ======================
`define STUDENT_NAME "Nguyen Hong Hai Nguyen"
`define STUDENT_ID   "EEEEIU22093"
`define ID_NUM       22093        // your ID as a number (waveform evidence)
`define ID_SEED      93           // last two digits of your ID
// ============================================================================
`timescale 1ns/1ps
module tb;
  reg  clk = 0, d = 0, s = 0;
  wire q_gate, q_df, q_bh;
  integer err = 0, k, seed = `ID_SEED;
  integer student_id = `ID_NUM;                  // visible in EPWave (decimal)
  reg [8*32:1] student_name = `STUDENT_NAME;     // visible with ASCII radix

  flop_ss_gate     u_gate (.clk(clk), .d(d), .s(s), .q(q_gate));
  flop_ss_dataflow u_df   (.clk(clk), .d(d), .s(s), .q(q_df));
  flop_ss_behav    u_bh   (.clk(clk), .d(d), .s(s), .q(q_bh));

  always #10 clk = ~clk;                         // 20 ns clock period

  always @(posedge clk) begin                    // sample 8 ns after each edge
    #8;
    if (q_gate !== q_bh || q_df !== q_bh) err = err + 1;
    $display("%t | s=%b d=%b | q_gate=%b q_df=%b q_bh=%b | %s", $time,
             s, d, q_gate, q_df, q_bh,
             (q_gate === q_bh && q_df === q_bh) ? "OK" : "MISMATCH");
  end

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 1 | D flip-flop with synchronous set");
    $display(" Student : %0s   ID : %0s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs  | gate / dataflow / behavioral | check");
    // ---- directed tests from the tutorial ----
    @(negedge clk) d = 1;
    @(negedge clk) d = 0;
    @(negedge clk) s = 1;                        // set wins over d = 0
    @(negedge clk) begin s = 0; d = 0; end
    // ---- personal random tests: number and values depend on your ID ----
    for (k = 0; k < 4 + `ID_SEED % 5; k = k + 1)
      @(negedge clk) begin d = $random(seed); s = $random(seed); end
    @(negedge clk) begin s = 0; d = 0; end
    @(negedge clk);
    $display("RESULT [%0s %0s] Example 1: %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
