`timescale 1ns/1ps
module tb;
  reg  g = 0, d = 1;                  // differ from first step -> events at t=0
  wire q_gate, q_df, q_bh;
  integer err = 0;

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
    step(1,0); step(1,1); step(1,0); step(1,1);  // transparent: q follows d
    step(0,1); step(0,0); step(0,1);             // opaque: q holds 1
    step(1,0);                                   // open again
    step(0,0); step(0,1);                        // hold 0
    $display("RESULT: %0d mismatches -> %s", err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
