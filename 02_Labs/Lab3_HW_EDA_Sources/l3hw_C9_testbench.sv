// Testbench for exercise C9 (seg7_gl) - applies the input vectors, prints the truth table and dumps a VCD
// Compare every printed row and the waveform with the expected truth table in the homework.
`timescale 1ns/1ps
module tb_C9;
  reg  [3:0] bcd;
  wire [6:0] hex;
  integer i, errors;
  // ---- instructor self-check
  reg [31:0] r_hex;
  // ----
  seg7_gl dut (.bcd(bcd), .hex(hex));

  task show; begin
    $display("%6t  %0d  |  %b", $time, bcd, hex);
  end endtask
  // ---- instructor self-check
  task check; begin
    r_hex = ~(bcd==0?7'h3F:bcd==1?7'h06:bcd==2?7'h5B:bcd==3?7'h4F:bcd==4?7'h66:bcd==5?7'h6D:bcd==6?7'h7D:bcd==7?7'h07:bcd==8?7'h7F:7'h6F);
    if ((hex !== r_hex[6:0])) begin errors = errors + 1;
      $display("MISMATCH at %0t", $time); end
  end endtask
  // ----

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_C9);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise %s - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093", "C9");   // TODO: personalize
    $display("  time  bcd  |  hex");
    bcd = 4'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    bcd = 4'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    bcd = 4'd2; #10; show;
    // ---- instructor self-check
    check;
    // ----
    bcd = 4'd3; #10; show;
    // ---- instructor self-check
    check;
    // ----
    bcd = 4'd4; #10; show;
    // ---- instructor self-check
    check;
    // ----
    bcd = 4'd5; #10; show;
    // ---- instructor self-check
    check;
    // ----
    bcd = 4'd6; #10; show;
    // ---- instructor self-check
    check;
    // ----
    bcd = 4'd7; #10; show;
    // ---- instructor self-check
    check;
    // ----
    bcd = 4'd8; #10; show;
    // ---- instructor self-check
    check;
    // ----
    bcd = 4'd9; #10; show;
    // ---- instructor self-check
    check;
    // ----
    // ---- instructor self-check
    $display("AUTOCHECK C9: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
