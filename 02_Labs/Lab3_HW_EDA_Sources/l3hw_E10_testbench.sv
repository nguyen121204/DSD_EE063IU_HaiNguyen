// Testbench for exercise E10 (gray_cnt3_gl) - reset, then let it run; check the state sequence row by row
`timescale 1ns/1ps
module tb_E10;
  reg  clk, clrn;
  wire [2:0] q;
  reg  [2:0] r;
  integer i, errors;
  gray_cnt3_gl dut (.clk(clk), .clrn(clrn), .q(q));
  always #10 clk = ~clk;
  reg [2:0] b; always @(posedge clk or negedge clrn) if (!clrn) b <= 0; else b <= b + 1;
  always @(*) r = b ^ (b >> 1);
  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_E10);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0; clk = 0; clrn = 0;
    $display("Exercise E10 - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093");   // TODO: personalize
    $display("  clock  q2 q1 q0");
    #15 clrn = 1; @(negedge clk);           // start on a falling edge, half a period before the first active edge
    for (i = 1; i <= 10; i = i + 1) begin
      @(negedge clk);
      $display("%5d    %b  %b  %b", i, q[2], q[1], q[0]);
      // ---- instructor self-check
      if (q !== r) begin errors = errors + 1; $display("MISMATCH"); end
      // ----
    end
    // ---- instructor self-check
    $display("AUTOCHECK E10: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
