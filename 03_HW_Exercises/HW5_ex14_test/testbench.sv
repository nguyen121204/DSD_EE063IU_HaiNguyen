`timescale 1ns/1ps
module tb;
  reg clk = 0, clr = 1, up_down = 1;
  wire [3:0] q_gate, q_df, q_bh;
  integer err = 0;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";

  cnt_updn_gate     u_gate (.clk(clk), .clr(clr), .up_down(up_down), .q(q_gate));
  cnt_updn_dataflow u_df   (.clk(clk), .clr(clr), .up_down(up_down), .q(q_df));
  cnt_updn_behav    u_bh   (.clk(clk), .clr(clr), .up_down(up_down), .q(q_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      if (q_gate !== q_bh || q_df !== q_bh) err = err + 1;
      $display("%t | %s up_down=%b | q_gate=%2d q_df=%2d q_bh=%2d | %s", $time, why, up_down,
               q_gate, q_df, q_bh, (q_gate === q_bh && q_df === q_bh) ? "OK" : "MISMATCH");
    end
  endtask

  always @(posedge clk) begin #8; check(" clk "); end

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 14 | 4-bit Up/Down Counter with async clear");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    $display("  time | event up_down | gate / dataflow / behavioral | check");
    #15 clr = 0;
    repeat (6) begin @(negedge clk); end            // up: 1..6
    up_down = 0;
    repeat (9) begin @(negedge clk); end            // down: 5..0, 15, 14, 13
    up_down = 1;
    repeat (3) begin @(negedge clk); end
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 14: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 14: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
