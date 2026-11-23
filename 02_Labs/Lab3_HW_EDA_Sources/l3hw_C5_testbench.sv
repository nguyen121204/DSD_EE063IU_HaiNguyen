// Testbench for exercise C5 (demux4_gl) - applies the input vectors, prints the truth table and dumps a VCD
// Compare every printed row and the waveform with the expected truth table in the homework.
`timescale 1ns/1ps
module tb_C5;
  reg  d;
  reg  [1:0] s;
  wire [3:0] y;
  integer i, errors;
  // ---- instructor self-check
  reg [31:0] r_y;
  // ----
  demux4_gl dut (.d(d), .s(s), .y(y));

  task show; begin
    $display("%6t  %b  %b  |  %b", $time, d, s, y);
  end endtask
  // ---- instructor self-check
  task check; begin
    r_y = d << s;
    if ((y !== r_y[3:0])) begin errors = errors + 1;
      $display("MISMATCH at %0t", $time); end
  end endtask
  // ----

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_C5);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise %s - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093", "C5");   // TODO: personalize
    $display("  time  d  s  |  y");
    for (i = 0; i < 8; i = i + 1) begin
      {d, s} = i; #10; show;
      // ---- instructor self-check
      check;
      // ----
    end
    // ---- instructor self-check
    $display("AUTOCHECK C5: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
