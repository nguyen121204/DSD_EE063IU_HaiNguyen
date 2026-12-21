// Testbench for exercise D2 (gated SR latch and gated D latch) - the D latch is TRANSPARENT while en = 1
`timescale 1ns/1ps
module tb_D2;
  reg  s, r, d, en;
  wire qsr, qnsr, qd, qnd;
  integer errors;
  gated_sr_latch u1 (.s(s), .r(r), .en(en), .q(qsr), .qn(qnsr));
  d_latch_gl     u2 (.d(d), .en(en), .q(qd), .qn(qnd));
  task step(input ve, input vs, input vr, input vd); begin
    en = ve; s = vs; r = vr; d = vd; #10;
    $display("%6t  en=%b | s=%b r=%b -> q=%b | d=%b -> q=%b qn=%b", $time, en, s, r, qsr, d, qd, qnd);
  end endtask
  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_D2);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise D2 - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093");   // TODO: personalize
    step(1, 0, 1, 0);   // reset SR latch, D latch loads 0
    step(1, 1, 0, 1);   // set, D = 1 passes through
    // ---- instructor self-check
    if (qsr !== 1 || qd !== 1) errors = errors + 1;
    // ----
    step(1, 0, 0, 0);   // hold SR, D follows 0
    // ---- instructor self-check
    if (qsr !== 1 || qd !== 0) errors = errors + 1;
    // ----
    step(1, 0, 0, 1);   // D follows 1
    step(0, 0, 1, 0);   // en = 0: both latches HOLD (r and d are ignored)
    // ---- instructor self-check
    if (qsr !== 1 || qd !== 1) errors = errors + 1;
    // ----
    step(0, 1, 0, 1);
    step(0, 0, 1, 0);
    // ---- instructor self-check
    if (qsr !== 1 || qd !== 1) errors = errors + 1;
    // ----
    step(1, 0, 1, 0);   // en = 1 again: reset and D = 0
    // ---- instructor self-check
    if (qsr !== 0 || qd !== 0) errors = errors + 1;
    // ----
    step(1, 0, 0, 1);
    step(0, 0, 0, 0);
    // ---- instructor self-check
    if (qd !== 1) errors = errors + 1;
    $display("AUTOCHECK D2: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
