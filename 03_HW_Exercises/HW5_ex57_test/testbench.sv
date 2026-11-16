`timescale 1ns/1ps
module tb;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";
  reg        clk = 0, en = 1;
  reg  [4:0] addr = 0;
  wire [3:0] d_gate, d_df, d_bh;
  integer    k, err = 0;

  rom_ro_gate     u_gate (.clk(clk), .en(en), .addr(addr), .data(d_gate));
  rom_ro_dataflow u_df   (.clk(clk), .en(en), .addr(addr), .data(d_df));
  rom_ro_behav    u_bh   (.clk(clk), .en(en), .addr(addr), .data(d_bh));

  always #10 clk = ~clk;

  reg [4:0] addr_prev = 0;  reg en_prev = 1;       // address seen at the last edge
  always @(posedge clk) begin addr_prev <= addr; en_prev <= en; end

  always @(posedge clk) begin
    #8;
    if (addr_prev < 16 && (d_gate !== d_bh || d_df !== d_bh)) err = err + 1;
    $display("%t | en=%b addr(sampled)=%2d | data gate=%b df=%b bh=%b | %s", $time, en_prev,
             addr_prev, d_gate, d_df, d_bh, (addr_prev >= 16) ? "don't care" :
             (d_gate === d_bh && d_df === d_bh) ? "OK" : "MISMATCH");
  end
  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 57 | ROM with Registered Output");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    for (k = 0; k < 16; k = k + 1) @(negedge clk) addr = k;   // all 16 words
    @(negedge clk) begin addr = 5'd3; en = 0; end            // en = 0: hold
    @(negedge clk) begin addr = 5'd20; en = 1; end           // addr >= 16
    @(negedge clk) addr = 5'd6;
    @(negedge clk);
    if (err == 0) $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 57: 0 mismatches -> PASS"); else $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 57: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
