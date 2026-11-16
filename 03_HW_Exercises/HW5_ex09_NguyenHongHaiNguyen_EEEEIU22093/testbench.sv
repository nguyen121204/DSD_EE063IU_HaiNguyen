`timescale 1ns/1ps
`define STUDENT_NAME "Nguyen Hong Hai Nguyen"
`define STUDENT_ID   "EEEEIU22093"
`define ID_NUM       22093
`define ID_SEED      93

module tb;
  reg clk = 0, clr = 1;
  wire [3:0] q_gate, q_df, q_bh;
  integer err = 0;
  integer seed = `ID_SEED;
  integer student_id = `ID_NUM;
  reg [8*32:1] student_name = `STUDENT_NAME;

  cnt_up_aclr_gate     u_gate (.clk(clk), .clr(clr), .q(q_gate));
  cnt_up_aclr_dataflow u_df   (.clk(clk), .clr(clr), .q(q_df));
  cnt_up_aclr_behav    u_bh   (.clk(clk), .clr(clr), .q(q_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      if (q_gate !== q_bh || q_df !== q_bh) err = err + 1;
      $display("%t | %s clr=%b | q_gate=%2d q_df=%2d q_bh=%2d | %s", $time, why, clr,
               q_gate, q_df, q_bh, (q_gate === q_bh && q_df === q_bh) ? "OK" : "MISMATCH");
    end
  endtask

  always @(posedge clk) begin #8; check(" clk "); end

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 9 | 4-bit Up Counter with async clear");
    $display(" Student : %0s   ID : %0s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | event clr | gate / dataflow / behavioral | check");
    #15 clr = 0;                          // release clear
    repeat (17) @(negedge clk);           // count 0..15 and wrap
    #4 clr = 1; #5 check("async");        // asynchronous clear mid-cycle
    #4 clr = 0;
    repeat (3) @(negedge clk);
    $display("RESULT [%0s %0s] Example 9: %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
