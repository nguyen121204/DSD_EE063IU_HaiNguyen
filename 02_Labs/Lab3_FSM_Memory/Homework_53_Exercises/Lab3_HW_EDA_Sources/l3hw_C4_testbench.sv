// Testbench for exercise C4 (mux_func) - applies the input vectors, prints the truth table and dumps a VCD
// Compare every printed row and the waveform with the expected truth table in the homework.
`timescale 1ns/1ps
module tb_C4;
  reg  A, B, C;
  wire F;
  integer i, errors;
  // ---- instructor self-check
  reg [31:0] r_F;
  // ----
  mux_func dut (.A(A), .B(B), .C(C), .F(F));

  task show; begin
    $display("%6t  %b  %b  %b  |  %b", $time, A, B, C, F);
  end endtask
  // ---- instructor self-check
  task check; begin
    r_F = ({A,B,C}==1)||({A,B,C}==2)||({A,B,C}==6)||({A,B,C}==7);
    if ((F !== r_F[0:0])) begin errors = errors + 1;
      $display("MISMATCH at %0t", $time); end
  end endtask
  // ----

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_C4);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise %s - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093", "C4");   // TODO: personalize
    $display("  time  A  B  C  |  F");
    for (i = 0; i < 8; i = i + 1) begin
      {A, B, C} = i; #10; show;
      // ---- instructor self-check
      check;
      // ----
    end
    // ---- instructor self-check
    $display("AUTOCHECK C4: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
