`timescale 1ns/1ps
module tb;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";
  reg  [7:0]  a;
  reg  [3:0]  b;
  wire [11:0] r_gate, r_df, r_bh;
  integer     k, err = 0;

  mul8x4_gate     u_gate (.a(a), .b(b), .res(r_gate));
  mul8x4_dataflow u_df   (.a(a), .b(b), .res(r_df));
  mul8x4_behav    u_bh   (.a(a), .b(b), .res(r_bh));

  task show;
    $display("%t | %3d x %2d | %4d  %4d  %4d  (%h)", $time, a, b,
             r_gate, r_df, r_bh, r_bh);
  endtask

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 38 | 8x4 Unsigned Multiplier");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    for (k = 0; k < 4096; k = k + 1) begin      // exhaustive: 256 x 16
      {a, b} = k; #1;
      if (r_gate !== a * b || r_df !== a * b || r_bh !== a * b) err = err + 1;
    end
    $display("Exhaustive check of 4096 products: %0d errors", err);
    $display("  time |   a x  b | gate  df    bh   (hex)");
    a = 214; b = 11; #10 show;
    a = 255; b = 15; #10 show;
    a = 100; b = 3;  #10 show;
    a = 17;  b = 0;  #10 show;
    if (err == 0) $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 38: 0 mismatches -> PASS"); else $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 38: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
