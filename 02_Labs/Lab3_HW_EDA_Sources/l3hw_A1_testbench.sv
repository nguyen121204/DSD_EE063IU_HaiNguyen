// Testbench for exercise A1 (gates3_gl) - applies the input vectors, prints the truth table and dumps a VCD
// Compare every printed row and the waveform with the expected truth table in the homework.
`timescale 1ns/1ps
module tb_A1;
  reg  a, b, c;
  wire y_and;
  wire y_or;
  wire y_nand;
  wire y_nor;
  wire y_xor;
  wire y_xnor;
  wire y_not;
  wire y_buf;
  integer i, errors;
  // ---- instructor self-check
  reg [31:0] r_y_and;
  reg [31:0] r_y_or;
  reg [31:0] r_y_nand;
  reg [31:0] r_y_nor;
  reg [31:0] r_y_xor;
  reg [31:0] r_y_xnor;
  reg [31:0] r_y_not;
  reg [31:0] r_y_buf;
  // ----
  gates3_gl dut (.a(a), .b(b), .c(c), .y_and(y_and), .y_or(y_or), .y_nand(y_nand), .y_nor(y_nor), .y_xor(y_xor), .y_xnor(y_xnor), .y_not(y_not), .y_buf(y_buf));

  task show; begin
    $display("%6t  %b  %b  %b  |  %b  %b  %b  %b  %b  %b  %b  %b", $time, a, b, c, y_and, y_or, y_nand, y_nor, y_xor, y_xnor, y_not, y_buf);
  end endtask
  // ---- instructor self-check
  task check; begin
    r_y_and = a&b&c;
    r_y_or = a|b|c;
    r_y_nand = ~(a&b&c);
    r_y_nor = ~(a|b|c);
    r_y_xor = a^b^c;
    r_y_xnor = ~(a^b^c);
    r_y_not = ~a;
    r_y_buf = a;
    if ((y_and !== r_y_and[0:0]) || (y_or !== r_y_or[0:0]) || (y_nand !== r_y_nand[0:0]) || (y_nor !== r_y_nor[0:0]) || (y_xor !== r_y_xor[0:0]) || (y_xnor !== r_y_xnor[0:0]) || (y_not !== r_y_not[0:0]) || (y_buf !== r_y_buf[0:0])) begin errors = errors + 1;
      $display("MISMATCH at %0t", $time); end
  end endtask
  // ----

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_A1);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise %s - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093", "A1");   // TODO: personalize
    $display("  time  a  b  c  |  y_and  y_or  y_nand  y_nor  y_xor  y_xnor  y_not  y_buf");
    for (i = 0; i < 8; i = i + 1) begin
      {a, b, c} = i; #10; show;
      // ---- instructor self-check
      check;
      // ----
    end
    // ---- instructor self-check
    $display("AUTOCHECK A1: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
