// Testbench for exercise B5b (rca8_gl) - applies the input vectors, prints the truth table and dumps a VCD
// Compare every printed row and the waveform with the expected truth table in the homework.
`timescale 1ns/1ps
module tb_B5b;
  reg  [7:0] a;
  reg  [7:0] b;
  reg  cin;
  wire [7:0] s;
  wire cout;
  integer i, errors;
  // ---- instructor self-check
  reg [31:0] r_s;
  reg [31:0] r_cout;
  // ----
  rca8_gl dut (.a(a), .b(b), .cin(cin), .s(s), .cout(cout));

  task show; begin
    $display("%6t  %0d  %0d  %b  |  %0d  %b", $time, a, b, cin, s, cout);
  end endtask
  // ---- instructor self-check
  task check; begin
    r_s = (a+b+cin) & 8'hFF;
    r_cout = (a+b+cin) >> 8;
    if ((s !== r_s[7:0]) || (cout !== r_cout[0:0])) begin errors = errors + 1;
      $display("MISMATCH at %0t", $time); end
  end endtask
  // ----

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_B5b);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise %s - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093", "B5b");   // TODO: personalize
    $display("  time  a  b  cin  |  s  cout");
    a = 8'd0; b = 8'd0; cin = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 8'd1; b = 8'd1; cin = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 8'd100; b = 8'd27; cin = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 8'd127; b = 8'd1; cin = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 8'd255; b = 8'd1; cin = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 8'd200; b = 8'd100; cin = 1'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 8'd15; b = 8'd1; cin = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 8'd240; b = 8'd16; cin = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 8'd128; b = 8'd128; cin = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 8'd255; b = 8'd255; cin = 1'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 8'd85; b = 8'd170; cin = 1'd1; #10; show;
    // ---- instructor self-check
    check;
    // ----
    a = 8'd99; b = 8'd99; cin = 1'd0; #10; show;
    // ---- instructor self-check
    check;
    // ----
    // ---- instructor self-check
    $dumpoff;
    for (i = 0; i < 131072; i = i + 1) begin {a, b, cin} = i; #1; check; end   // exhaustive, not printed
    // ----
    // ---- instructor self-check
    $display("AUTOCHECK B5b: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
