// Testbench for exercise B12 (incneg_top) - applies the input vectors, prints the truth table and dumps a VCD
// Compare every printed row and the waveform with the expected truth table in the homework.
`timescale 1ns/1ps
module tb_B12;
  reg  [3:0] a;
  wire [3:0] inc;
  wire cout;
  wire [3:0] neg;
  integer i, errors;
  // ---- instructor self-check
  reg [31:0] r_inc;
  reg [31:0] r_cout;
  reg [31:0] r_neg;
  // ----
  incneg_top dut (.a(a), .inc(inc), .cout(cout), .neg(neg));

  task show; begin
    $display("%6t  %0d  |  %0d  %b  %0d", $time, a, inc, cout, neg);
  end endtask
  // ---- instructor self-check
  task check; begin
    r_inc = (a+1)&4'hF;
    r_cout = a==15;
    r_neg = (-a)&4'hF;
    if ((inc !== r_inc[3:0]) || (cout !== r_cout[0:0]) || (neg !== r_neg[3:0])) begin errors = errors + 1;
      $display("MISMATCH at %0t", $time); end
  end endtask
  // ----

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_B12);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise %s - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093", "B12");   // TODO: personalize
    $display("  time  a  |  inc  cout  neg");
    for (i = 0; i < 16; i = i + 1) begin
      {a} = i; #10; show;
      // ---- instructor self-check
      check;
      // ----
    end
    // ---- instructor self-check
    $display("AUTOCHECK B12: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
