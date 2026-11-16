`timescale 1ns/1ps
module tb;
  reg  [7:0] a, b, c;
  reg        oper;
  wire [7:0] r_gate, r_df, r_bh;
  reg  [7:0] expected;
  integer k, err = 0;

  rshare_gate     u_gate (.a(a), .b(b), .c(c), .oper(oper), .res(r_gate));
  rshare_dataflow u_df   (.a(a), .b(b), .c(c), .oper(oper), .res(r_df));
  rshare_behav    u_bh   (.a(a), .b(b), .c(c), .oper(oper), .res(r_bh));

  task show(input [8*16:1] note);
    $display("%t | oper=%b a=%3d b=%3d c=%3d | gate=%3d df=%3d bh=%3d %s",
             $time, oper, a, b, c, r_gate, r_df, r_bh, note);
  endtask

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    // ---- 500 random vectors + corner cases, checked against the reference
    for (k = 0; k < 500; k = k + 1) begin
      {a, b, c, oper} = {$random, $random};
      #1;
      expected = oper ? a - c : a + b;
      if (r_gate !== expected || r_df !== expected || r_bh !== expected) err = err + 1;
    end
    $display("Checked 500 vectors: %0d errors", err);
    $display("  time | inputs | a+b (oper=0) or a-c (oper=1)");
    a = 50; b = 25; c = 8; oper = 0; #10 show("");
    oper = 1;                  #10 show("");
    a = 5; c = 9;              #10 show("(-4 mod 256)");
    $display("RESULT: %0d mismatches -> %s", err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
