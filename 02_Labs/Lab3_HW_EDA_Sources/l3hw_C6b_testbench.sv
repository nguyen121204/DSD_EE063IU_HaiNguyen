// Testbench for exercise C6b (dec3to8_gl) - applies the input vectors, prints the truth table and dumps a VCD
// Compare every printed row and the waveform with the expected truth table in the homework.
`timescale 1ns/1ps
module tb_C6b;
  reg  en;
  reg  [2:0] a;
  wire [7:0] y;
  integer i, errors;
  // ---- instructor self-check
  reg [31:0] r_y;
  // ----
  dec3to8_gl dut (.en(en), .a(a), .y(y));

  task show; begin
    $display("%6t  %b  %b  |  %b", $time, en, a, y);
  end endtask
  // ---- instructor self-check
  task check; begin
    r_y = en ? (8'b1 << a) : 8'b0;
    if ((y !== r_y[7:0])) begin errors = errors + 1;
      $display("MISMATCH at %0t", $time); end
  end endtask
  // ----

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_C6b);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise %s - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093", "C6b");   // TODO: personalize
    $display("  time  en  a  |  y");
    for (i = 0; i < 16; i = i + 1) begin
      {en, a} = i; #10; show;
      // ---- instructor self-check
      check;
      // ----
    end
    // ---- instructor self-check
    $display("AUTOCHECK C6b: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
