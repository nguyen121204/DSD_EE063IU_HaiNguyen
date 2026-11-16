`timescale 1ns/1ps
module tb;
  reg  g = 1, d = 0, clr = 0;
  wire q_gate, q_df, q_bh;
  integer err = 0;

  latch_clr_gate     u_gate (.g(g), .d(d), .clr(clr), .q(q_gate));
  latch_clr_dataflow u_df   (.g(g), .d(d), .clr(clr), .q(q_df));
  latch_clr_behav    u_bh   (.g(g), .d(d), .clr(clr), .q(q_bh));

  task step(input c, input gv, input dv);
    begin
      clr = c; g = gv; d = dv; #10;
      if (q_gate !== q_bh || q_df !== q_bh) err = err + 1;
      $display("%t | clr=%b g=%b d=%b | q_gate=%b q_df=%b q_bh=%b | %s", $time,
               clr, g, d, q_gate, q_df, q_bh,
               (q_gate === q_bh && q_df === q_bh) ? "OK" : "MISMATCH");
    end
  endtask

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    step(0,1,1); step(0,0,0);          // load 1, then hold 1
    step(1,0,0);                       // clear while opaque
    step(0,0,1);                       // still 0 (hold)
    step(0,1,1);                       // transparent -> 1
    step(1,1,1);                       // clear beats g = 1, d = 1
    step(0,1,1);                       // released -> follows d again
    step(0,0,0);
    $display("RESULT: %0d mismatches -> %s", err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
