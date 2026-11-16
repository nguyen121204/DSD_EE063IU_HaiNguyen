`timescale 1ns/1ps
module tb;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";
  reg        clk = 0, reset = 1, x1 = 0;
  wire       o_gate, o_df, o_bh;
  integer    k, err = 0;
  reg [15:0] xseq = 16'b1010_0110_1100_1011;   // x1 values, MSB first

  fsm2_gate     u_gate (.clk(clk), .reset(reset), .x1(x1), .outp(o_gate));
  fsm2_dataflow u_df   (.clk(clk), .reset(reset), .x1(x1), .outp(o_df));
  fsm2_behav    u_bh   (.clk(clk), .reset(reset), .x1(x1), .outp(o_bh));

  always #10 clk = ~clk;

  function [8*2:1] sname(input [1:0] st);
    sname = (st == 2'b00) ? "s1" : (st == 2'b01) ? "s2" : (st == 2'b10) ? "s3" :
            (st == 2'b11) ? "s4" : "??";
  endfunction

  always @(posedge clk) begin
    #8;
    if (o_gate !== o_bh || o_df !== o_bh || u_gate.state !== u_bh.state) err = err + 1;
    $display("%t | reset=%b x1=%b | state=%s | outp gate=%b df=%b bh=%b | %s", $time,
             reset, x1, sname(u_bh.state), o_gate, o_df, o_bh,
             (o_gate === o_bh && o_df === o_bh && u_gate.state === u_bh.state) ? "OK" : "MISMATCH");
  end

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 60 | FSM 2-Process Moore Machine");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    #15 reset = 0;
    for (k = 0; k < 16; k = k + 1)
      @(negedge clk) x1 = xseq[15-k];
    #3 reset = 1; #5 reset = 0;                 // asynchronous reset mid-cycle
    repeat (3) @(negedge clk);
    if (err == 0) $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 60: 0 mismatches -> PASS"); else $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 60: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
