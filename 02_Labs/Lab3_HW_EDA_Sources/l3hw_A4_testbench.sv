// Testbench for exercise A4 (range_detect) - applies the input vectors, prints the truth table and dumps a VCD
// Compare every printed row and the waveform with the expected truth table in the homework.
`timescale 1ns/1ps
module tb_A4;
  reg  x1, x2, x3, x4;
  wire z1;
  integer i, errors;
  // ---- instructor self-check
  reg [31:0] r_z1;
  // ----
  range_detect dut (.x1(x1), .x2(x2), .x3(x3), .x4(x4), .z1(z1));

  task show; begin
    $display("%6t  %b  %b  %b  %b  |  %b", $time, x1, x2, x3, x4, z1);
  end endtask
  // ---- instructor self-check
  task check; begin
    r_z1 = (({x1,x2,x3,x4} > 3 && {x1,x2,x3,x4} <= 8) || ({x1,x2,x3,x4} >= 10 && {x1,x2,x3,x4} < 15));
    if ((z1 !== r_z1[0:0])) begin errors = errors + 1;
      $display("MISMATCH at %0t", $time); end
  end endtask
  // ----

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_A4);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise %s - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093", "A4");   // TODO: personalize
    $display("  time  x1  x2  x3  x4  |  z1");
    for (i = 0; i < 16; i = i + 1) begin
      {x1, x2, x3, x4} = i; #10; show;
      // ---- instructor self-check
      check;
      // ----
    end
    // ---- instructor self-check
    $display("AUTOCHECK A4: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
