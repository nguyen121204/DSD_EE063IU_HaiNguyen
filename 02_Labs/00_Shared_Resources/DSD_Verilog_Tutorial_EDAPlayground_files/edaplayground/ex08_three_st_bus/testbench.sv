`timescale 1ns/1ps
module tb;
  reg  ta = 0, tb_ = 0, ia = 1, ib = 1;      // differ from step 1 (time-0 events)
  wire bus_gate, bus_df, bus_bh;          // each wire has TWO drivers
  integer err = 0;

  three_st2_gate     ga (.t(ta),  .i(ia), .o(bus_gate));
  three_st2_gate     gb (.t(tb_), .i(ib), .o(bus_gate));
  three_st2_dataflow da (.t(ta),  .i(ia), .o(bus_df));
  three_st2_dataflow db (.t(tb_), .i(ib), .o(bus_df));
  three_st2_behav    ba (.t(ta),  .i(ia), .o(bus_bh));
  three_st2_behav    bb (.t(tb_), .i(ib), .o(bus_bh));

  task step(input a_t, input a_i, input b_t, input b_i, input [8*11:1] what);
    begin
      ta = a_t; ia = a_i; tb_ = b_t; ib = b_i; #10;
      if (bus_gate !== bus_bh || bus_df !== bus_bh) err = err + 1;
      $display("%t | ta=%b ia=%b tb=%b ib=%b | bus: gate=%b df=%b bh=%b | %s | %s",
               $time, ta, ia, tb_, ib, bus_gate, bus_df, bus_bh, what,
               (bus_gate === bus_bh && bus_df === bus_bh) ? "OK" : "MISMATCH");
    end
  endtask

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    step(1,0, 1,0, "floating   ");
    step(0,1, 1,0, "A drives 1 ");
    step(0,0, 1,1, "A drives 0 ");
    step(1,0, 0,1, "B drives 1 ");
    step(1,1, 0,0, "B drives 0 ");
    step(0,1, 0,0, "CONTENTION ");
    step(0,1, 0,1, "both same  ");
    step(1,1, 1,1, "floating   ");
    $display("RESULT: %0d mismatches -> %s", err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
