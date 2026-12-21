// Testbench for exercise B9 (mult2x2_gl) - applies the input vectors, prints the truth table and dumps a VCD
// Compare every printed row and the waveform with the expected truth table in the homework.
`timescale 1ns/1ps
module tb_B9;
  reg  [1:0] a;
  reg  [1:0] b;
  wire [3:0] p;
  integer i, errors;
  // ---- instructor self-check
  reg [31:0] r_p;
  // ----
  mult2x2_gl dut (.a(a), .b(b), .p(p));

  task show; begin
    $display("%6t  %0d  %0d  |  %0d", $time, a, b, p);
  end endtask
  // ---- instructor self-check
  task check; begin
    r_p = a*b;
    if ((p !== r_p[3:0])) begin errors = errors + 1;
      $display("MISMATCH at %0t", $time); end
  end endtask
  // ----

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_B9);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise %s - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093", "B9");   // TODO: personalize
    $display("  time  a  b  |  p");
    for (i = 0; i < 16; i = i + 1) begin
      {a, b} = i; #10; show;
      // ---- instructor self-check
      check;
      // ----
    end
    // ---- instructor self-check
    $display("AUTOCHECK B9: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
