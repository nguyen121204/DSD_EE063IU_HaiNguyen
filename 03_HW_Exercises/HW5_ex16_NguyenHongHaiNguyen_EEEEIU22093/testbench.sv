`timescale 1ns/1ps
module tb;
  reg  clk = 0, clr = 1;
  wire [3:0] q_gate, q_df, q_bh, q_bh16;
  integer err = 0;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";

  cnt_mod_gate                          u_gate (.clk(clk), .clr(clr), .q(q_gate));
  cnt_mod_dataflow #(.W(4), .MAX(10))   u_df   (.clk(clk), .clr(clr), .q(q_df));
  cnt_mod_behav    #(.MAX_SQRT(4), .MAX(10)) u_bh (.clk(clk), .clr(clr), .q(q_bh));
  cnt_mod_behav                         u_def  (.clk(clk), .clr(clr), .q(q_bh16)); // MAX=16

  always #10 clk = ~clk;

  always @(posedge clk) begin
    #8;
    if (q_gate !== q_bh || q_df !== q_bh) err = err + 1;
    $display("%t | clr=%b | mod10: q_gate=%0d q_df=%0d q_bh=%0d | default(mod16)=%2d | %s",
             $time, clr, q_gate, q_df, q_bh, q_bh16,
             (q_gate === q_bh && q_df === q_bh) ? "OK" : "MISMATCH");
  end

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 16 | 4-bit Up Counter with Modulo Maximum");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    $display("  time | clr | mod10: gate/df/bh | default(mod16) | check");
    #15 clr = 0;
    repeat (22) begin @(negedge clk); end
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 16: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 16: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
