// Testbench for exercise B1 (ha_nand) - applies the input vectors, prints the truth table and dumps a VCD
// Compare every printed row and the waveform with the expected truth table in the homework.
`timescale 1ns/1ps
module tb_B1;
  reg  a, b;
  wire s;
  wire c;
  integer i, errors;
  // ---- instructor self-check
  reg [31:0] r_s;
  reg [31:0] r_c;
  // ----
  ha_nand dut (.a(a), .b(b), .s(s), .c(c));

  task show; begin
    $display("%6t  %b  %b  |  %b  %b", $time, a, b, s, c);
  end endtask
  // ---- instructor self-check
  task check; begin
    r_s = a^b;
    r_c = a&b;
    if ((s !== r_s[0:0]) || (c !== r_c[0:0])) begin errors = errors + 1;
      $display("MISMATCH at %0t", $time); end
  end endtask
  // ----

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_B1);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise %s - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093", "B1");   // TODO: personalize
    $display("  time  a  b  |  s  c");
    for (i = 0; i < 4; i = i + 1) begin
      {a, b} = i; #10; show;
      // ---- instructor self-check
      check;
      // ----
    end
    // ---- instructor self-check
    $display("AUTOCHECK B1: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
