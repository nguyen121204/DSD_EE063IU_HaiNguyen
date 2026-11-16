`timescale 1ns/1ps
module tb;
  reg clk = 0, clr = 1;
  wire signed [3:0] q_gate, q_df, q_bh;
  integer err = 0;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";

  cnt_signed_gate     u_gate (.clk(clk), .clr(clr), .q(q_gate));
  cnt_signed_dataflow u_df   (.clk(clk), .clr(clr), .q(q_df));
  cnt_signed_behav    u_bh   (.clk(clk), .clr(clr), .q(q_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      if (q_gate !== q_bh || q_df !== q_bh) err = err + 1;
      $display("%t | %s clr=%b | q_gate=%3d q_df=%3d q_bh=%3d | %s", $time, why, clr,
               q_gate, q_df, q_bh, (q_gate === q_bh && q_df === q_bh) ? "OK" : "MISMATCH");
    end
  endtask

  always @(posedge clk) begin #8; check(" clk "); end

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 15 | 4-bit Signed Up Counter with async reset");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    $display("  time | event clr | gate / dataflow / behavioral | check");
    #15 clr = 0;
    repeat (18) begin @(negedge clk); end
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 15: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 15: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
