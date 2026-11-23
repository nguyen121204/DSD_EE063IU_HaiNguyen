// Testbench for exercise D1 (SR latches) - set, hold, reset, hold, forbidden input, then release
`timescale 1ns/1ps
module tb_D1;
  reg  s, r, sn, rn;
  wire q1, qn1, q2, qn2;
  integer errors;
  sr_latch_nor  u1 (.s(s),   .r(r),   .q(q1), .qn(qn1));
  sr_latch_nand u2 (.sn(sn), .rn(rn), .q(q2), .qn(qn2));
  task step(input vs, input vr, input [8*10-1:0] what); begin
    s = vs; r = vr; sn = ~vs; rn = ~vr; #10;
    $display("%6t  s=%b r=%b (sn=%b rn=%b) | NOR: q=%b qn=%b | NAND: q=%b qn=%b  %0s", $time, s, r, sn, rn, q1, qn1, q2, qn2, what);
  end endtask
  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_D1);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise D1 - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093");   // TODO: personalize
    step(0, 0, "power-up");
    step(1, 0, "set");
    // ---- instructor self-check
    if (q1 !== 1 || qn1 !== 0 || q2 !== 1 || qn2 !== 0) errors = errors + 1;
    // ----
    step(0, 0, "hold");
    // ---- instructor self-check
    if (q1 !== 1 || q2 !== 1) errors = errors + 1;
    // ----
    step(0, 1, "reset");
    // ---- instructor self-check
    if (q1 !== 0 || qn1 !== 1 || q2 !== 0 || qn2 !== 1) errors = errors + 1;
    // ----
    step(0, 0, "hold");
    // ---- instructor self-check
    if (q1 !== 0 || q2 !== 0) errors = errors + 1;
    // ----
    step(1, 0, "set");
    step(1, 1, "forbidden");
    // ---- instructor self-check
    if (q1 !== 0 || qn1 !== 0 || q2 !== 1 || qn2 !== 1) errors = errors + 1;
    // ----
    step(0, 1, "reset");
    step(0, 0, "hold");
    // ---- instructor self-check
    $display("AUTOCHECK D1: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
