`timescale 1ns/1ps
module tb;
  reg clk = 0, load = 0;
  reg [3:0] d = 4'd0;
  wire [3:0] q_gate, q_df, q_bh;
  integer err = 0;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";

  cnt_aload_gate     u_gate (.clk(clk), .load(load), .d(d), .q(q_gate));
  cnt_aload_dataflow u_df   (.clk(clk), .load(load), .d(d), .q(q_df));
  cnt_aload_behav    u_bh   (.clk(clk), .load(load), .d(d), .q(q_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      if (q_gate !== q_bh || q_df !== q_bh) err = err + 1;
      $display("%t | %s load=%b d=%2d | q_gate=%2d q_df=%2d q_bh=%2d | %s", $time, why, load, d,
               q_gate, q_df, q_bh, (q_gate === q_bh && q_df === q_bh) ? "OK" : "MISMATCH");
    end
  endtask

  always @(posedge clk) begin #8; check(" clk "); end

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd");
    $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 11 | 4-bit Up Counter with async load");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    $display("  time | event load   d | gate / dataflow / behavioral | check");
    #2 d = 4'd3; load = 1; #4 check("load ");   // load 3 before any clock edge
    #1 load = 0;                                // release 3 ns before the edge
    repeat (4) begin
      @(negedge clk);
    end
    #3 d = 4'd13; load = 1; #4 check("load "); // async load mid-cycle
    #1 load = 0;                                // released well before the edge
    repeat (5) begin
      @(negedge clk);
    end
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 11: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 11: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
