// Testbench for exercise A7 (parity_top) - applies the input vectors, prints the truth table and dumps a VCD
// Compare every printed row and the waveform with the expected truth table in the homework.
`timescale 1ns/1ps
module tb_A7;
  reg  [3:0] d;
  reg  p_in;
  wire p_gen;
  wire err;
  integer i, errors;
  // ---- instructor self-check
  reg [31:0] r_p_gen;
  reg [31:0] r_err;
  // ----
  parity_top dut (.d(d), .p_in(p_in), .p_gen(p_gen), .err(err));

  task show; begin
    $display("%6t  %b  %b  |  %b  %b", $time, d, p_in, p_gen, err);
  end endtask
  // ---- instructor self-check
  task check; begin
    r_p_gen = ^d;
    r_err = ^{d,p_in};
    if ((p_gen !== r_p_gen[0:0]) || (err !== r_err[0:0])) begin errors = errors + 1;
      $display("MISMATCH at %0t", $time); end
  end endtask
  // ----

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_A7);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise %s - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093", "A7");   // TODO: personalize
    $display("  time  d  p_in  |  p_gen  err");
    for (i = 0; i < 32; i = i + 1) begin
      {d, p_in} = i; #10; show;
      // ---- instructor self-check
      check;
      // ----
    end
    // ---- instructor self-check
    $display("AUTOCHECK A7: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
