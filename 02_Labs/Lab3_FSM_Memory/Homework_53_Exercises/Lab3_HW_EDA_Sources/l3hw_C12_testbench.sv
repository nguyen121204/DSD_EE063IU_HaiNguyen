// Testbench for exercise C12 (alu4_gl) - applies the input vectors, prints the truth table and dumps a VCD
// Compare every printed row and the waveform with the expected truth table in the homework.
`timescale 1ns/1ps
module tb_C12;
  reg  [1:0] op;
  reg  [3:0] a;
  reg  [3:0] b;
  wire [3:0] y;
  wire cout;
  wire v;
  wire zero;
  integer i, errors;
  // ---- instructor self-check
  reg [31:0] r_y;
  reg [31:0] r_cout;
  reg [31:0] r_v;
  reg [31:0] r_zero;
  // ----
  alu4_gl dut (.op(op), .a(a), .b(b), .y(y), .cout(cout), .v(v), .zero(zero));

  task show; begin
    $display("%6t  %b  %b(%0d)  %b(%0d)  |  %b(%0d)  %b  %b  %b", $time, op, a, a, b, b, y, y, cout, v, zero);
  end endtask
  // ---- instructor self-check
  task check; begin
    r_y = op==0 ? a&b : op==1 ? a|b : op==2 ? (a+b)&15 : (a-b)&15;
    r_cout = op==2 ? (a+b)>>4 : op==3 ? ((a+(~b&15)+1)>>4) : 0;
    r_v = op==2 ? ((a[3]==b[3]) && ((((a+b)>>3)&1) != a[3])) : op==3 ? ((a[3]!=b[3]) && ((((a-b)>>3)&1) != a[3])) : 0;
    r_zero = (op==0 ? a&b : op==1 ? a|b : op==2 ? (a+b)&15 : (a-b)&15) == 0;
    if ((y !== r_y[3:0]) || (cout !== r_cout[0:0]) || (v !== r_v[0:0]) || (zero !== r_zero[0:0])) begin errors = errors + 1;
      $display("MISMATCH at %0t", $time); end
  end endtask
  // ----

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_C12);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise %s - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093", "C12");   // TODO: personalize
    $display("  time  op  a  b  |  y  cout  v  zero");
    op = 2'd0; a = 4'd12; b = 4'd10; #10; show;
    // ---- instructor self-check
    check;
    // ----
    op = 2'd1; a = 4'd12; b = 4'd10; #10; show;
    // ---- instructor self-check
    check;
    // ----
    op = 2'd2; a = 4'd12; b = 4'd10; #10; show;
    // ---- instructor self-check
    check;
    // ----
    op = 2'd3; a = 4'd12; b = 4'd10; #10; show;
    // ---- instructor self-check
    check;
    // ----
    op = 2'd0; a = 4'd5; b = 4'd10; #10; show;
    // ---- instructor self-check
    check;
    // ----
    op = 2'd1; a = 4'd5; b = 4'd10; #10; show;
    // ---- instructor self-check
    check;
    // ----
    op = 2'd2; a = 4'd7; b = 4'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    op = 2'd3; a = 4'd7; b = 4'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    op = 2'd2; a = 4'd9; b = 4'd7; #10; show;
    // ---- instructor self-check
    check;
    // ----
    op = 2'd3; a = 4'd3; b = 4'd3; #10; show;
    // ---- instructor self-check
    check;
    // ----
    op = 2'd3; a = 4'd2; b = 4'd3; #10; show;
    // ---- instructor self-check
    check;
    // ----
    op = 2'd2; a = 4'd8; b = 4'd8; #10; show;
    // ---- instructor self-check
    check;
    // ----
    op = 2'd3; a = 4'd8; b = 4'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    op = 2'd2; a = 4'd5; b = 4'd4; #10; show;
    // ---- instructor self-check
    check;
    // ----
    op = 2'd0; a = 4'd15; b = 4'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    op = 2'd1; a = 4'd0; b = 4'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    // ---- instructor self-check
    $dumpoff;
    for (i = 0; i < 1024; i = i + 1) begin {op, a, b} = i; #1; check; end   // exhaustive, not printed
    // ----
    // ---- instructor self-check
    $display("AUTOCHECK C12: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
