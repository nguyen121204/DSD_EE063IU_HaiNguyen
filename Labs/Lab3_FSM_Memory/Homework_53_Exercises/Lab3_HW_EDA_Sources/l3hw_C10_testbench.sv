// Testbench for exercise C10 (gray_top) - applies the input vectors, prints the truth table and dumps a VCD
// Compare every printed row and the waveform with the expected truth table in the homework.
`timescale 1ns/1ps
module tb_C10;
  reg  [3:0] b;
  wire [3:0] g;
  wire [3:0] b_back;
  integer i, errors;
  // ---- instructor self-check
  reg [31:0] r_g;
  reg [31:0] r_b_back;
  // ----
  gray_top dut (.b(b), .g(g), .b_back(b_back));

  task show; begin
    $display("%6t  %b(%0d)  |  %b  %b", $time, b, b, g, b_back);
  end endtask
  // ---- instructor self-check
  task check; begin
    r_g = b ^ (b>>1);
    r_b_back = b;
    if ((g !== r_g[3:0]) || (b_back !== r_b_back[3:0])) begin errors = errors + 1;
      $display("MISMATCH at %0t", $time); end
  end endtask
  // ----

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_C10);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise %s - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093", "C10");   // TODO: personalize
    $display("  time  b  |  g  b_back");
    for (i = 0; i < 16; i = i + 1) begin
      {b} = i; #10; show;
      // ---- instructor self-check
      check;
      // ----
    end
    // ---- instructor self-check
    $display("AUTOCHECK C10: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
