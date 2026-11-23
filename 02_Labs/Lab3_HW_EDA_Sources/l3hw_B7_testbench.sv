// Testbench for exercise B7 (cla4_gl) - applies the input vectors, prints the truth table and dumps a VCD
// Compare every printed row and the waveform with the expected truth table in the homework.
`timescale 1ns/1ps
module tb_B7;
  reg  [3:0] a;
  reg  [3:0] b;
  reg  c0;
  wire [3:0] s;
  wire c4;
  integer i, errors;
  // ---- instructor self-check
  reg [31:0] r_s;
  reg [31:0] r_c4;
  // ----
  cla4_gl dut (.a(a), .b(b), .c0(c0), .s(s), .c4(c4));

  task show; begin
    $display("%6t  %0d  %0d  %b  |  %0d  %b", $time, a, b, c0, s, c4);
  end endtask
  // ---- instructor self-check
  task check; begin
    r_s = (a+b+c0) & 4'hF;
    r_c4 = (a+b+c0) >> 4;
    if ((s !== r_s[3:0]) || (c4 !== r_c4[0:0])) begin errors = errors + 1;
      $display("MISMATCH at %0t", $time); end
  end endtask
  // ----

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_B7);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise %s - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093", "B7");   // TODO: personalize
    $display("  time  a  b  c0  |  s  c4");
    a = 4'd0; b = 4'd0; c0 = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd1; b = 4'd1; c0 = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd5; b = 4'd3; c0 = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd7; b = 4'd8; c0 = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd9; b = 4'd6; c0 = 1'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd15; b = 4'd1; c0 = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd8; b = 4'd8; c0 = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd15; b = 4'd15; c0 = 1'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd10; b = 4'd5; c0 = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd12; b = 4'd3; c0 = 1'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd6; b = 4'd9; c0 = 1'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd15; b = 4'd0; c0 = 1'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd3; b = 4'd12; c0 = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd11; b = 4'd7; c0 = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd4; b = 4'd4; c0 = 1'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd13; b = 4'd14; c0 = 1'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    // ---- instructor self-check
    $dumpoff;
    for (i = 0; i < 512; i = i + 1) begin {a, b, c0} = i; #1; check; end   // exhaustive, not printed
    // ----
    // ---- instructor self-check
    $display("AUTOCHECK B7: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
