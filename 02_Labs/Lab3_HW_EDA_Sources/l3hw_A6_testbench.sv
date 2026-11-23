// Testbench for exercise A6 (majority3_top) - applies the input vectors, prints the truth table and dumps a VCD
// Compare every printed row and the waveform with the expected truth table in the homework.
`timescale 1ns/1ps
module tb_A6;
  reg  a, b, c;
  wire z_gl;
  wire z_udp;
  integer i, errors;
  // ---- instructor self-check
  reg [31:0] r_z_gl;
  reg [31:0] r_z_udp;
  // ----
  majority3_top dut (.a(a), .b(b), .c(c), .z_gl(z_gl), .z_udp(z_udp));

  task show; begin
    $display("%6t  %b  %b  %b  |  %b  %b", $time, a, b, c, z_gl, z_udp);
  end endtask
  // ---- instructor self-check
  task check; begin
    r_z_gl = (a+b+c)>=2;
    r_z_udp = (a+b+c)>=2;
    if ((z_gl !== r_z_gl[0:0]) || (z_udp !== r_z_udp[0:0])) begin errors = errors + 1;
      $display("MISMATCH at %0t", $time); end
  end endtask
  // ----

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_A6);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise %s - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093", "A6");   // TODO: personalize
    $display("  time  a  b  c  |  z_gl  z_udp");
    for (i = 0; i < 8; i = i + 1) begin
      {a, b, c} = i; #10; show;
      // ---- instructor self-check
      check;
      // ----
    end
    // ---- instructor self-check
    $display("AUTOCHECK A6: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
