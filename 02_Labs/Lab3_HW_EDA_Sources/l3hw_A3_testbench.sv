// Testbench for exercise A3 (nor_universal) - applies the input vectors, prints the truth table and dumps a VCD
// Compare every printed row and the waveform with the expected truth table in the homework.
`timescale 1ns/1ps
module tb_A3;
  reg  a, b;
  wire y_not;
  wire y_or;
  wire y_and;
  wire y_nand;
  wire y_xnor;
  integer i, errors;
  // ---- instructor self-check
  reg [31:0] r_y_not;
  reg [31:0] r_y_or;
  reg [31:0] r_y_and;
  reg [31:0] r_y_nand;
  reg [31:0] r_y_xnor;
  // ----
  nor_universal dut (.a(a), .b(b), .y_not(y_not), .y_or(y_or), .y_and(y_and), .y_nand(y_nand), .y_xnor(y_xnor));

  task show; begin
    $display("%6t  %b  %b  |  %b  %b  %b  %b  %b", $time, a, b, y_not, y_or, y_and, y_nand, y_xnor);
  end endtask
  // ---- instructor self-check
  task check; begin
    r_y_not = ~a;
    r_y_or = a|b;
    r_y_and = a&b;
    r_y_nand = ~(a&b);
    r_y_xnor = ~(a^b);
    if ((y_not !== r_y_not[0:0]) || (y_or !== r_y_or[0:0]) || (y_and !== r_y_and[0:0]) || (y_nand !== r_y_nand[0:0]) || (y_xnor !== r_y_xnor[0:0])) begin errors = errors + 1;
      $display("MISMATCH at %0t", $time); end
  end endtask
  // ----

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_A3);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise %s - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093", "A3");   // TODO: personalize
    $display("  time  a  b  |  y_not  y_or  y_and  y_nand  y_xnor");
    for (i = 0; i < 4; i = i + 1) begin
      {a, b} = i; #10; show;
      // ---- instructor self-check
      check;
      // ----
    end
    // ---- instructor self-check
    $display("AUTOCHECK A3: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
