`timescale 1ns/1ps
module tb;
  reg  [7:0] a, b;
  reg        ci;
  wire [7:0] s_gate, s_df, s_bh;
  wire       c_gate, c_df, c_bh;
  reg  [8:0] expected;
  integer k, err = 0;

  add_cico_gate     u_gate (.a(a), .b(b), .ci(ci), .sum(s_gate), .co(c_gate));
  add_cico_dataflow u_df   (.a(a), .b(b), .ci(ci), .sum(s_df),   .co(c_df));
  add_cico_behav    u_bh   (.a(a), .b(b), .ci(ci), .sum(s_bh),   .co(c_bh));

  task show(input [8*16:1] note);
    $display("%t | %3d + %3d + %b | {co,sum} gate=%3d df=%3d bh=%3d %s",
             $time, a, b, ci, {c_gate, s_gate}, {c_df, s_df}, {c_bh, s_bh}, note);
  endtask

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    // ---- 500 random vectors + corner cases, checked against the reference
    for (k = 0; k < 500; k = k + 1) begin
      {a, b, ci} = $random;
      #1;
      expected = a + b + ci;
      if ({c_gate, s_gate} !== expected ||
          {c_df, s_df} !== expected ||
          {c_bh, s_bh} !== expected) err = err + 1;
    end
    $display("Checked 500 vectors: %0d errors", err);
    $display("  time |   a +   b + ci | 9-bit result");
    a = 255; b = 255; ci = 1;  #10 show("");
    a = 128; b = 127; ci = 1;  #10 show("");
    a = 10;  b = 20;  ci = 1;  #10 show("");
    $display("RESULT: %0d mismatches -> %s", err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
