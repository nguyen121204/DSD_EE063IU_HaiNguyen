// ============================================================================
//  DSD Homework 5 - Example 6: 4-bit Latch with Inverted Gate and Asynchronous Preset
//  Testbench for the three models (gate / data-flow / behav)
// ============================================================================
// ======================= STUDENT IDENTIFICATION =============================
`define STUDENT_NAME "Nguyen Hong Hai Nguyen"
`define STUDENT_ID   "EEEEIU22093"
`define ID_NUM       22093           // your ID as a number (waveform evidence)
`define ID_SEED      93              // last two digits of your ID
// ============================================================================

`timescale 1ns/1ps
module tb;
  reg        g = 1, pre = 0;
  reg  [3:0] d = 4'h0;
  wire [3:0] q_gate, q_df, q_bh;
  integer err = 0;
  integer k, seed = `ID_SEED;                 // personal random seed
  integer student_id = `ID_NUM;               // visible in EPWave (decimal)
  reg [8*32:1] student_name = `STUDENT_NAME;  // visible with ASCII radix

  latch4_ng_pre_gate     u_gate (.g(g), .d(d), .pre(pre), .q(q_gate));
  latch4_ng_pre_dataflow u_df   (.g(g), .d(d), .pre(pre), .q(q_df));
  latch4_ng_pre_behav    u_bh   (.g(g), .d(d), .pre(pre), .q(q_bh));

  task step(input p, input gv, input [3:0] dv);
    begin
      pre <= p;
      g   <= gv;
      d   <= dv;
      #10;
      if (q_gate !== q_bh || q_df !== q_bh) err = err + 1;
      $display("%t | pre=%b g=%b d=%h | q_gate=%h q_df=%h q_bh=%h | %s", $time,
               pre, g, d, q_gate, q_df, q_bh,
               (q_gate === q_bh && q_df === q_bh) ? "OK" : "MISMATCH");
    end
  endtask

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 6 | 4-bit Latch with inverted gate & async preset");
    $display(" Student : %0s   ID : %0s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs         | gate / dataflow / behavioral | check");
    step(0,0,4'h3); step(0,0,4'h6);    // transparent (g = 0)
    step(0,1,4'h9); step(0,1,4'hA);    // hold 6
    step(1,1,4'hA);                    // preset -> F
    step(0,1,4'h2);                    // hold F
    step(0,0,4'h2); step(0,0,4'h8);    // transparent again
    for (k = 0; k < 4 + `ID_SEED % 5; k = k + 1)
      step($random(seed) & 1'b1, $random(seed) & 1'b1, $random(seed) & 4'hF);
    $display("RESULT [%0s %0s] Example 6: %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
