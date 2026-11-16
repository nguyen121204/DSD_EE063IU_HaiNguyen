`timescale 1ns/1ps
module tb;
  reg clk = 0, clr = 1;
  reg [3:0] d = 4'd0;
  wire [3:0] q_gate, q_df, q_bh;
  integer err = 0;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";

  accum_gate     u_gate (.clk(clk), .clr(clr), .d(d), .q(q_gate));
  accum_dataflow u_df   (.clk(clk), .clr(clr), .d(d), .q(q_df));
  accum_behav    u_bh   (.clk(clk), .clr(clr), .d(d), .q(q_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      if (q_gate !== q_bh || q_df !== q_bh) err = err + 1;
      $display("%t | %s clr=%b d=%2d | q_gate=%2d q_df=%2d q_bh=%2d | %s", $time, why, clr, d,
               q_gate, q_df, q_bh, (q_gate === q_bh && q_df === q_bh) ? "OK" : "MISMATCH");
    end
  endtask

  always @(posedge clk) begin #8; check(" clk "); end

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 17 | 4-bit Up Accumulator with async clear");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    $display("  time | event clr d | gate / dataflow / behavioral | check");
    #15 clr = 0; d = 4'd3;
    repeat (3) begin @(negedge clk); end            // 3, 6, 9
    d = 4'd5;
    repeat (3) begin @(negedge clk); end            // 14, 3 (19 mod 16), 8
    d = 4'd1;
    repeat (2) begin @(negedge clk); end
    d = 4'd15;                            // +15 = -1 (mod 16)
    repeat (3) begin @(negedge clk); end
    #4 clr = 1; #5 check("async");
    #4 clr = 0; d = 4'd7;
    repeat (2) begin @(negedge clk); end
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 17: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 17: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
