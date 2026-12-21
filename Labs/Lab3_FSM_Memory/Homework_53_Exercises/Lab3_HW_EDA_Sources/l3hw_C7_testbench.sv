// Testbench for exercise C7 (fa_dec_gl) - applies the input vectors, prints the truth table and dumps a VCD
// Compare every printed row and the waveform with the expected truth table in the homework.
`timescale 1ns/1ps
module tb_C7;
  reg  a, b, cin;
  wire s;
  wire cout;
  integer i, errors;
  // ---- instructor self-check
  reg [31:0] r_s;
  reg [31:0] r_cout;
  // ----
  fa_dec_gl dut (.a(a), .b(b), .cin(cin), .s(s), .cout(cout));

  task show; begin
    $display("%6t  %b  %b  %b  |  %b  %b", $time, a, b, cin, s, cout);
  end endtask
  // ---- instructor self-check
  task check; begin
    r_s = a^b^cin;
    r_cout = (a+b+cin)>=2;
    if ((s !== r_s[0:0]) || (cout !== r_cout[0:0])) begin errors = errors + 1;
      $display("MISMATCH at %0t", $time); end
  end endtask
  // ----

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_C7);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise %s - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093", "C7");   // TODO: personalize
    $display("  time  a  b  cin  |  s  cout");
    for (i = 0; i < 8; i = i + 1) begin
      {a, b, cin} = i; #10; show;
      // ---- instructor self-check
      check;
      // ----
    end
    // ---- instructor self-check
    $display("AUTOCHECK C7: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
