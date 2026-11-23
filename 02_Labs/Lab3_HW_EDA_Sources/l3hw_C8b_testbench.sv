// Testbench for exercise C8b (pri4to2_gl) - applies the input vectors, prints the truth table and dumps a VCD
// Compare every printed row and the waveform with the expected truth table in the homework.
`timescale 1ns/1ps
module tb_C8b;
  reg  [3:0] d;
  wire [1:0] y;
  wire v;
  integer i, errors;
  // ---- instructor self-check
  reg [31:0] r_y;
  reg [31:0] r_v;
  // ----
  pri4to2_gl dut (.d(d), .y(y), .v(v));

  task show; begin
    $display("%6t  %b  |  %b  %b", $time, d, y, v);
  end endtask
  // ---- instructor self-check
  task check; begin
    r_y = d[3]?3:d[2]?2:d[1]?1:0;
    r_v = |d;
    if ((y !== r_y[1:0]) || (v !== r_v[0:0])) begin errors = errors + 1;
      $display("MISMATCH at %0t", $time); end
  end endtask
  // ----

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_C8b);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise %s - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093", "C8b");   // TODO: personalize
    $display("  time  d  |  y  v");
    for (i = 0; i < 16; i = i + 1) begin
      {d} = i; #10; show;
      // ---- instructor self-check
      check;
      // ----
    end
    // ---- instructor self-check
    $display("AUTOCHECK C8b: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
