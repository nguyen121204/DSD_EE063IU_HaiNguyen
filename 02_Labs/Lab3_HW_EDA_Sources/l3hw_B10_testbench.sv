// Testbench for exercise B10 (mult4x4_gl) - applies the input vectors, prints the truth table and dumps a VCD
// Compare every printed row and the waveform with the expected truth table in the homework.
`timescale 1ns/1ps
module tb_B10;
  reg  [3:0] a;
  reg  [3:0] b;
  wire [7:0] p;
  integer i, errors;
  // ---- instructor self-check
  reg [31:0] r_p;
  // ----
  mult4x4_gl dut (.a(a), .b(b), .p(p));

  task show; begin
    $display("%6t  %0d  %0d  |  %0d", $time, a, b, p);
  end endtask
  // ---- instructor self-check
  task check; begin
    r_p = a*b;
    if ((p !== r_p[7:0])) begin errors = errors + 1;
      $display("MISMATCH at %0t", $time); end
  end endtask
  // ----

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_B10);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise %s - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093", "B10");   // TODO: personalize
    $display("  time  a  b  |  p");
    a = 4'd0; b = 4'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd1; b = 4'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd2; b = 4'd3; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd3; b = 4'd5; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd7; b = 4'd7; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd9; b = 4'd9; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd15; b = 4'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd1; b = 4'd15; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd15; b = 4'd15; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd12; b = 4'd11; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd8; b = 4'd8; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd10; b = 4'd13; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd6; b = 4'd14; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd5; b = 4'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd4; b = 4'd15; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd13; b = 4'd13; #10; show;
    // ---- instructor self-check
    check;
    // ----
    // ---- instructor self-check
    for (i = 0; i < 256; i = i + 1) begin {a, b} = i; #1; check; end   // exhaustive, not printed
    // ----
    // ---- instructor self-check
    $display("AUTOCHECK B10: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
