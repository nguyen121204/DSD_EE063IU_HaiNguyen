`timescale 1ns/1ps
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module tb;
  reg        clk = 1'b0, rst = 1'b0, load = 1'b0, en = 1'b0;
  reg  [3:0] d = 4'b0000;
  wire [3:0] q_str, q_df, q_beh;
  reg  [3:0] exp_q;
  integer cyc, errors = 0;

  lfsr4_str u1 (clk, rst, load, en, d, q_str);
  lfsr4_df  u2 (clk, rst, load, en, d, q_df);
  lfsr4_beh u3 (clk, rst, load, en, d, q_beh);

  always #5 clk = ~clk; // 100 MHz

  task check_state(input [127:0] tag);
    begin
      if (q_str === exp_q && q_df === exp_q && q_beh === exp_q)
        $display(" %5t | %-14s | exp=%h | str=%h df=%h beh=%h | PASS",
                 $time, tag, exp_q, q_str, q_df, q_beh);
      else begin
        $display(" %5t | %-14s | exp=%h | str=%h df=%h beh=%h | FAIL",
                 $time, tag, exp_q, q_str, q_df, q_beh);
        errors = errors + 1;
      end
    end
  endtask

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("DSD_HW4_EEEEIU22093_P5_V | Nguyen Hong Hai Nguyen (EEEEIU22093)");

    // 1. Reset
    rst = 1'b1; exp_q = 4'b0001; #2;
    check_state("async_reset");
    @(negedge clk); rst = 1'b0;

    // 2. 15 shifts -> must return to 1
    en = 1'b1; load = 1'b0;
    for (cyc = 1; cyc <= 15; cyc = cyc + 1) begin
      @(posedge clk);
      exp_q = {exp_q[2:0], exp_q[3] ^ exp_q[2]};
      @(negedge clk);
      check_state("shift");
    end

    // 3. Hold with en = 0
    en = 1'b0;
    @(posedge clk); @(negedge clk); check_state("hold_1");
    @(posedge clk); @(negedge clk); check_state("hold_2");

    // 4. Load 1010 and shift
    load = 1'b1; d = 4'b1010;
    @(posedge clk); exp_q = 4'b1010; @(negedge clk); check_state("load_A");
    load = 1'b0; en = 1'b1;
    @(posedge clk); exp_q = {exp_q[2:0], exp_q[3] ^ exp_q[2]}; @(negedge clk); check_state("shift_after_A");

    // 5. Load 0000 (lock-up)
    load = 1'b1; d = 4'b0000;
    @(posedge clk); exp_q = 4'b0000; @(negedge clk); check_state("load_0_lockup");
    load = 1'b0; en = 1'b1;
    @(posedge clk); exp_q = 4'b0000; @(negedge clk); check_state("lockup_stay_0");

    // 6. Async reset between clock edges
    #2; rst = 1'b1; exp_q = 4'b0001; #1;
    check_state("midcycle_rst");
    #2; rst = 1'b0;

    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
