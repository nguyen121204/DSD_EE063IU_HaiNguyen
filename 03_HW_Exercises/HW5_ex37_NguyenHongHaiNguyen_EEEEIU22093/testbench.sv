`timescale 1ns/1ps
module tb;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";
  reg  [7:0] a, b;
  wire       c_gate, c_df, c_bh;
  reg        expected;
  integer k, err = 0;

  cmp_ge_gate     u_gate (.a(a), .b(b), .cmp(c_gate));
  cmp_ge_dataflow u_df   (.a(a), .b(b), .cmp(c_df));
  cmp_ge_behav    u_bh   (.a(a), .b(b), .cmp(c_bh));

  task show(input [8*16:1] note);
    $display("%t | a=%3d b=%3d | cmp gate=%b df=%b bh=%b %s",
             $time, a, b, c_gate, c_df, c_bh, note);
  endtask

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 37 | 8-bit Unsigned Greater-or-Equal Comparator");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    // ---- 500 random vectors + corner cases, checked against the reference
    for (k = 0; k < 500; k = k + 1) begin
      {a, b} = $random;
      if (k % 50 == 0) b = a;               // include equal operands
      #1;
      expected = (a >= b);
      if (c_gate !== expected || c_df !== expected || c_bh !== expected) err = err + 1;
    end
    $display("Checked 500 vectors: %0d errors", err);
    $display("  time | operands | a >= b ?");
    a = 100; b = 30;           #10 show("");
    a = 30;  b = 100;          #10 show("");
    a = 77;  b = 77;           #10 show("");
    a = 0;   b = 255;          #10 show("");
    a = 255; b = 0;            #10 show("");
    if (err == 0) $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 37: 0 mismatches -> PASS"); else $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 37: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
