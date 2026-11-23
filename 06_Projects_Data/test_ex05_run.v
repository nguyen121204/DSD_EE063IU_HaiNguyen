`timescale 1ns/1ps
module dlatch_sr_gate (input g, input d, input set, input rst, output q, output qn);
  wire d_bar, s, r;
  not (d_bar, d);
  and (s, d, g);
  and (r, d_bar, g);
  wire s_tot, r_tot;
  or (s_tot, s, set);
  or (r_tot, r, rst);
  nor #1 (qn, s_tot, q);
  nor #1 (q, r_tot, qn);
endmodule

module latch_clr_gate (input g, input d, input clr, output q);
  wire qn;
  dlatch_sr_gate u_l (.g(g), .d(d), .set(1'b0), .rst(clr), .q(q), .qn(qn));
endmodule

module latch_clr_dataflow (input g, input d, input clr, output q);
  assign q = clr ? 1'b0 : (g ? d : q);
endmodule

module latch_clr_behav (input g, input d, input clr, output reg q);
  always @(g or d or clr) begin
    if (clr) q <= 1'b0;
    else if (g) q <= d;
  end
endmodule

module tb;
  reg  g = 1, d = 0, clr = 0;
  wire q_gate, q_df, q_bh;
  integer err = 0;
  integer k, seed = 93;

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
    step(0,1,1); step(0,0,0);
    step(1,0,0); step(0,0,1);
    step(0,1,1); step(1,1,1);
    step(0,1,1); step(0,0,0);
    for (k = 0; k < 4 + 93 % 5; k = k + 1)
      step($random(seed), $random(seed), $random(seed));
    step(0, 0, 0);
    $display("RESULT: %0d mismatches -> %s", err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
