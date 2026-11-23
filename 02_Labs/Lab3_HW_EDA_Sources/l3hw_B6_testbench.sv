// Testbench for exercise B6 (addsub4_gl) - applies the input vectors, prints the truth table and dumps a VCD
// Compare every printed row and the waveform with the expected truth table in the homework.
`timescale 1ns/1ps
module tb_B6;
  reg  [3:0] a;
  reg  [3:0] b;
  reg  m;
  wire [3:0] s;
  wire cout;
  wire v;
  integer i, errors;
  // ---- instructor self-check
  reg [31:0] r_s;
  reg [31:0] r_cout;
  reg [31:0] r_v;
  // ----
  addsub4_gl dut (.a(a), .b(b), .m(m), .s(s), .cout(cout), .v(v));

  task show; begin
    $display("%6t  %0d  %0d  %b  |  %0d  %b  %b", $time, a, b, m, s, cout, v);
  end endtask
  // ---- instructor self-check
  task check; begin
    r_s = (m ? a-b : a+b) & 4'hF;
    r_cout = m ? ((a + (~b & 4'hF) + 1) >> 4) : ((a+b) >> 4);
    r_v = m ? ((a[3]!=b[3]) && (((a-b)>>3 & 1) != a[3])) : ((a[3]==b[3]) && (((a+b)>>3 & 1) != a[3]));
    if ((s !== r_s[3:0]) || (cout !== r_cout[0:0]) || (v !== r_v[0:0])) begin errors = errors + 1;
      $display("MISMATCH at %0t", $time); end
  end endtask
  // ----

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_B6);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise %s - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093", "B6");   // TODO: personalize
    $display("  time  a  b  m  |  s  cout  v");
    a = 4'd5; b = 4'd3; m = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd5; b = 4'd3; m = 1'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd3; b = 4'd5; m = 1'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd7; b = 4'd1; m = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd7; b = 4'd1; m = 1'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd8; b = 4'd1; m = 1'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd4; b = 4'd4; m = 1'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd0; b = 4'd1; m = 1'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd6; b = 4'd7; m = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd15; b = 4'd1; m = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd2; b = 4'd2; m = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd9; b = 4'd6; m = 1'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd12; b = 4'd4; m = 1'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd8; b = 4'd8; m = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd7; b = 4'd9; m = 1'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd1; b = 4'd15; m = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    // ---- instructor self-check
    $dumpoff;
    for (i = 0; i < 512; i = i + 1) begin {a, b, m} = i; #1; check; end   // exhaustive, not printed
    // ----
    // ---- instructor self-check
    $display("AUTOCHECK B6: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
