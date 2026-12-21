`timescale 1ns/1ps
module tb;
  reg        a = 1, b = 1, c = 1, d = 1;
  reg  [1:0] s = 2'b11;
  wire       o_gate, o_df, o_bh;
  integer    err = 0;

  mux3_latch_gate     u_gate (.a(a), .b(b), .c(c), .d(d), .s(s), .o(o_gate));
  mux3_latch_dataflow u_df   (.a(a), .b(b), .c(c), .d(d), .s(s), .o(o_df));
  mux3_latch_behav    u_bh   (.a(a), .b(b), .c(c), .d(d), .s(s), .o(o_bh));

  task step(input [1:0] sv, input av, input bv, input cv, input [8*12:1] note);
    begin
      s = sv; a = av; b = bv; c = cv; #10;
      if (o_gate !== o_bh || o_df !== o_bh) err = err + 1;
      $display("%t | s=%b a=%b b=%b c=%b | o_gate=%b o_df=%b o_bh=%b | %s | %s",
               $time, s, a, b, c, o_gate, o_df, o_bh, note,
               (o_gate === o_bh && o_df === o_bh) ? "OK" : "MISMATCH");
    end
  endtask

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    step(2'b00, 0,1,1, "select a    ");
    step(2'b01, 0,1,0, "select b    ");
    step(2'b10, 0,1,0, "select c    ");
    step(2'b11, 0,1,0, "hold (latch)");     // 10 -> 11 : latch closes
    step(2'b11, 1,0,1, "still hold  ");     // inputs change, o keeps 0
    step(2'b00, 1,0,1, "select a    ");
    step(2'b10, 1,0,1, "select c    ");
    step(2'b11, 0,0,0, "hold (latch)");     // keeps 1
    $display("RESULT: %0d mismatches -> %s", err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
