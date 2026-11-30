// Testbench for exercise B5a (rca4_gl) - applies the input vectors, prints the truth table and dumps a VCD
// Compare every printed row and the waveform with the expected truth table in the homework.
`timescale 1ns/1ps
module tb_B5a;
  reg  [3:0] a;
  reg  [3:0] b;
  reg  cin;
  wire [3:0] s;
  wire cout;
  integer i, errors;
  // ---- instructor self-check
  reg [31:0] r_s;
  reg [31:0] r_cout;
  // ----
  rca4_gl dut (.a(a), .b(b), .cin(cin), .s(s), .cout(cout));

  task show; begin
    $display("%6t  %0d  %0d  %b  |  %0d  %b", $time, a, b, cin, s, cout);
  end endtask
  // ---- instructor self-check
  task check; begin
    r_s = (a+b+cin) & 4'hF;
    r_cout = (a+b+cin) >> 4;
    if ((s !== r_s[3:0]) || (cout !== r_cout[0:0])) begin errors = errors + 1;
      $display("MISMATCH at %0t", $time); end
  end endtask
  // ----

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_B5a);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise %s - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093", "B5a");   // TODO: personalize
    $display("  time  a  b  cin  |  s  cout");
    a = 4'd0; b = 4'd0; cin = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd1; b = 4'd1; cin = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd5; b = 4'd3; cin = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd7; b = 4'd8; cin = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd9; b = 4'd6; cin = 1'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd15; b = 4'd1; cin = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd8; b = 4'd8; cin = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd15; b = 4'd15; cin = 1'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd10; b = 4'd5; cin = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd12; b = 4'd3; cin = 1'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd6; b = 4'd9; cin = 1'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd15; b = 4'd0; cin = 1'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd3; b = 4'd12; cin = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd11; b = 4'd7; cin = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd4; b = 4'd4; cin = 1'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 4'd13; b = 4'd14; cin = 1'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    // ---- instructor self-check
    $dumpoff;
    for (i = 0; i < 512; i = i + 1) begin {a, b, cin} = i; #1; check; end   // exhaustive, not printed
    // ----
    // ---- instructor self-check
    $display("AUTOCHECK B5a: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
