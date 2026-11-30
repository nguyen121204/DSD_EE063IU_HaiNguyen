// Testbench for exercise C8a (enc8to3_gl) - applies the input vectors, prints the truth table and dumps a VCD
// Compare every printed row and the waveform with the expected truth table in the homework.
`timescale 1ns/1ps
module tb_C8a;
  reg  [7:0] x;
  wire [2:0] y;
  integer i, errors;
  // ---- instructor self-check
  reg [31:0] r_y;
  // ----
  enc8to3_gl dut (.x(x), .y(y));

  task show; begin
    $display("%6t  %b  |  %b", $time, x, y);
  end endtask
  // ---- instructor self-check
  task check; begin
    r_y = (x[7]?7:x[6]?6:x[5]?5:x[4]?4:x[3]?3:x[2]?2:x[1]?1:0);
    if ((y !== r_y[2:0])) begin errors = errors + 1;
      $display("MISMATCH at %0t", $time); end
  end endtask
  // ----

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_C8a);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise %s - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093", "C8a");   // TODO: personalize
    $display("  time  x  |  y");
    x = 8'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    x = 8'd2; #10; show;
    // ---- instructor self-check
    check;
    // ----
    x = 8'd4; #10; show;
    // ---- instructor self-check
    check;
    // ----
    x = 8'd8; #10; show;
    // ---- instructor self-check
    check;
    // ----
    x = 8'd16; #10; show;
    // ---- instructor self-check
    check;
    // ----
    x = 8'd32; #10; show;
    // ---- instructor self-check
    check;
    // ----
    x = 8'd64; #10; show;
    // ---- instructor self-check
    check;
    // ----
    x = 8'd128; #10; show;
    // ---- instructor self-check
    check;
    // ----
    // ---- instructor self-check
    $display("AUTOCHECK C8a: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
