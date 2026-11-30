// Testbench for exercise C1 (mux2x4_gl) - applies the input vectors, prints the truth table and dumps a VCD
// Compare every printed row and the waveform with the expected truth table in the homework.
`timescale 1ns/1ps
module tb_C1;
  reg  s;
  reg  [3:0] i0;
  reg  [3:0] i1;
  wire [3:0] y;
  integer i, errors;
  // ---- instructor self-check
  reg [31:0] r_y;
  // ----
  mux2x4_gl dut (.s(s), .i0(i0), .i1(i1), .y(y));

  task show; begin
    $display("%6t  %b  %b  %b  |  %b", $time, s, i0, i1, y);
  end endtask
  // ---- instructor self-check
  task check; begin
    r_y = s ? i1 : i0;
    if ((y !== r_y[3:0])) begin errors = errors + 1;
      $display("MISMATCH at %0t", $time); end
  end endtask
  // ----

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_C1);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise %s - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093", "C1");   // TODO: personalize
    $display("  time  s  i0  i1  |  y");
    s = 1'd0; i0 = 4'd10; i1 = 4'd5; #10; show;
    // ---- instructor self-check
    check;
    // ----
    s = 1'd1; i0 = 4'd10; i1 = 4'd5; #10; show;
    // ---- instructor self-check
    check;
    // ----
    s = 1'd0; i0 = 4'd15; i1 = 4'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    s = 1'd1; i0 = 4'd15; i1 = 4'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    s = 1'd0; i0 = 4'd3; i1 = 4'd12; #10; show;
    // ---- instructor self-check
    check;
    // ----
    s = 1'd1; i0 = 4'd3; i1 = 4'd12; #10; show;
    // ---- instructor self-check
    check;
    // ----
    s = 1'd0; i0 = 4'd9; i1 = 4'd6; #10; show;
    // ---- instructor self-check
    check;
    // ----
    s = 1'd1; i0 = 4'd9; i1 = 4'd6; #10; show;
    // ---- instructor self-check
    check;
    // ----
    // ---- instructor self-check
    $dumpoff;
    for (i = 0; i < 512; i = i + 1) begin {s, i0, i1} = i; #1; check; end   // exhaustive, not printed
    // ----
    // ---- instructor self-check
    $display("AUTOCHECK C1: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
