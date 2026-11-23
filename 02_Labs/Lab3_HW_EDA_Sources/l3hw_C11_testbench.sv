// Testbench for exercise C11 (shl4_gl) - applies the input vectors, prints the truth table and dumps a VCD
// Compare every printed row and the waveform with the expected truth table in the homework.
`timescale 1ns/1ps
module tb_C11;
  reg  [1:0] sh;
  reg  [3:0] a;
  wire [3:0] y;
  integer i, errors;
  // ---- instructor self-check
  reg [31:0] r_y;
  // ----
  shl4_gl dut (.sh(sh), .a(a), .y(y));

  task show; begin
    $display("%6t  %b  %b  |  %b", $time, sh, a, y);
  end endtask
  // ---- instructor self-check
  task check; begin
    r_y = (a << sh) & 4'hF;
    if ((y !== r_y[3:0])) begin errors = errors + 1;
      $display("MISMATCH at %0t", $time); end
  end endtask
  // ----

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_C11);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise %s - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093", "C11");   // TODO: personalize
    $display("  time  sh  a  |  y");
    sh = 2'd0; a = 4'd11; #10; show;
    // ---- instructor self-check
    check;
    // ----
    sh = 2'd1; a = 4'd11; #10; show;
    // ---- instructor self-check
    check;
    // ----
    sh = 2'd2; a = 4'd11; #10; show;
    // ---- instructor self-check
    check;
    // ----
    sh = 2'd3; a = 4'd11; #10; show;
    // ---- instructor self-check
    check;
    // ----
    sh = 2'd0; a = 4'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    sh = 2'd1; a = 4'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    sh = 2'd2; a = 4'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    sh = 2'd3; a = 4'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    sh = 2'd0; a = 4'd15; #10; show;
    // ---- instructor self-check
    check;
    // ----
    sh = 2'd1; a = 4'd15; #10; show;
    // ---- instructor self-check
    check;
    // ----
    sh = 2'd2; a = 4'd15; #10; show;
    // ---- instructor self-check
    check;
    // ----
    sh = 2'd3; a = 4'd15; #10; show;
    // ---- instructor self-check
    check;
    // ----
    sh = 2'd0; a = 4'd6; #10; show;
    // ---- instructor self-check
    check;
    // ----
    sh = 2'd1; a = 4'd6; #10; show;
    // ---- instructor self-check
    check;
    // ----
    sh = 2'd2; a = 4'd6; #10; show;
    // ---- instructor self-check
    check;
    // ----
    sh = 2'd3; a = 4'd6; #10; show;
    // ---- instructor self-check
    check;
    // ----
    // ---- instructor self-check
    for (i = 0; i < 64; i = i + 1) begin {sh, a} = i; #1; check; end   // exhaustive, not printed
    // ----
    // ---- instructor self-check
    $display("AUTOCHECK C11: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
