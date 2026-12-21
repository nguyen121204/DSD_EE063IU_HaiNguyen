// Testbench for exercise B8 (cmp4_gl) - applies the input vectors, prints the truth table and dumps a VCD
// Compare every printed row and the waveform with the expected truth table in the homework.
`timescale 1ns/1ps
module tb_B8;
  reg  [3:0] a;
  reg  [3:0] b;
  wire lt;
  wire eq;
  wire gt;
  integer i, errors;
  // ---- instructor self-check
  reg [31:0] r_lt;
  reg [31:0] r_eq;
  reg [31:0] r_gt;
  // ----
  cmp4_gl dut (.a(a), .b(b), .lt(lt), .eq(eq), .gt(gt));

  task show; begin
    $display("%6t  %0d  %0d  |  %b  %b  %b", $time, a, b, lt, eq, gt);
  end endtask
  // ---- instructor self-check
  task check; begin
    r_lt = a<b;
    r_eq = a==b;
    r_gt = a>b;
    if ((lt !== r_lt[0:0]) || (eq !== r_eq[0:0]) || (gt !== r_gt[0:0])) begin errors = errors + 1;
      $display("MISMATCH at %0t", $time); end
  end endtask
  // ----

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_B8);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise %s - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093", "B8");   // TODO: personalize
    $display("  time  a  b  |  lt  eq  gt");
    a = 4'd0; b = 4'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd3; b = 4'd5; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd5; b = 4'd3; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd9; b = 4'd9; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd8; b = 4'd7; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd7; b = 4'd8; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd15; b = 4'd14; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd14; b = 4'd15; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd1; b = 4'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd0; b = 4'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd12; b = 4'd12; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd10; b = 4'd6; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd6; b = 4'd10; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd15; b = 4'd15; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd4; b = 4'd12; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd13; b = 4'd2; #10; show;
    // ---- instructor self-check
    check;
    // ----
    // ---- instructor self-check
    for (i = 0; i < 256; i = i + 1) begin {a, b} = i; #1; check; end   // exhaustive, not printed
    // ----
    // ---- instructor self-check
    $display("AUTOCHECK B8: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
