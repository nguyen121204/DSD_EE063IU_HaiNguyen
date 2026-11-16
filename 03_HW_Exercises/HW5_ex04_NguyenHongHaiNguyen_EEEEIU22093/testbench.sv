// ============================================================================
//  DSD Homework 5 - Example 4: D Latch with Positive Gate
//  Testbench for the three models (gate / data-flow / behav)
// ============================================================================
// ======================= STUDENT IDENTIFICATION (EDIT) ======================
`define STUDENT_NAME "Nguyen Hong Hai Nguyen"
`define STUDENT_ID   "EEEEIU22093"
`define ID_NUM       22093           // your ID as a number (waveform evidence)
`define ID_SEED      93              // last two digits of your ID
// ============================================================================

`timescale 1ns/1ps
module tb;
  reg  g = 0, d = 1;                  // differ from first step -> events at t=0
  wire q_gate, q_df, q_bh;
  integer err = 0;
  integer k, seed = `ID_SEED;                 // personal random seed
  integer student_id = `ID_NUM;               // visible in EPWave (decimal)
  reg [8*32:1] student_name = `STUDENT_NAME;  // visible with ASCII radix

  latch_p_gate     u_gate (.g(g), .d(d), .q(q_gate));
  latch_p_dataflow u_df   (.g(g), .d(d), .q(q_df));
  latch_p_behav    u_bh   (.g(g), .d(d), .q(q_bh));

  task step(input gv, input dv);                 // apply, wait, check
    begin
      g = gv; d = dv; #10;
      if (q_gate !== q_bh || q_df !== q_bh) err = err + 1;
      $display("%t | g=%b d=%b | q_gate=%b q_df=%b q_bh=%b | %s", $time, g, d,
               q_gate, q_df, q_bh,
               (q_gate === q_bh && q_df === q_bh) ? "OK" : "MISMATCH");
    end
  endtask

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 4 | D Latch with Positive Gate");
    $display(" Student : %0s   ID : %0s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs  | gate / dataflow / behavioral | check");
    step(1,0); step(1,1); step(1,0); step(1,1);  // transparent: q follows d
    step(0,1); step(0,0); step(0,1);             // opaque: q holds 1
    step(1,0);                                   // open again
    step(0,0); step(0,1);                        // hold 0
    for (k = 0; k < 4 + `ID_SEED % 5; k = k + 1)
      step($random(seed), $random(seed));
    step(0, 0);
    $display("RESULT [%0s %0s] Example 4: %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
