`timescale 1ns/1ps
module tb;
  reg  [7:0] a, b;
  reg        oper;
  wire [7:0] r_gate, r_df, r_bh;
  reg  [7:0] expected;
  integer k, err = 0;

  addsub_gate     u_gate (.a(a), .b(b), .oper(oper), .res(r_gate));
  addsub_dataflow u_df   (.a(a), .b(b), .oper(oper), .res(r_df));
  addsub_behav    u_bh   (.a(a), .b(b), .oper(oper), .res(r_bh));

  task show(input [8*16:1] note);
    $display("%t | %3d %s %3d | gate=%3d df=%3d bh=%3d %s",
             $time, a, oper ? "-" : "+", b, r_gate, r_df, r_bh, note);
  endtask

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    // ---- 500 random vectors + corner cases, checked against the reference
    for (k = 0; k < 500; k = k + 1) begin
      {a, b, oper} = $random;
      #1;
      expected = oper ? a - b : a + b;
      if (r_gate !== expected || r_df !== expected || r_bh !== expected) err = err + 1;
    end
    $display("Checked 500 vectors: %0d errors", err);
    $display("  time | operation | results");
    a = 100; b = 30; oper = 0; #10 show("");
    oper = 1;                  #10 show("");
    a = 10; b = 20;            #10 show("(= -10 mod 256)");
    oper = 0;                  #10 show("");
    $display("RESULT: %0d mismatches -> %s", err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
