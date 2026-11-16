`timescale 1ns/1ps

module tb;
  reg  [7:0] sel = 8'hFF;
  wire [2:0] code_gate, code_df, code_bh;
  integer    k, err = 0, j;
  reg  [2:0] expected;
  integer    seed = 93;
  integer    student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";

  prio_enc_gate     u_gate (.sel(sel), .code(code_gate));
  prio_enc_dataflow u_df   (.sel(sel), .code(code_df));
  prio_enc_behav    u_bh   (.sel(sel), .code(code_bh));

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 31 | 8-to-3 Priority Encoder");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    for (k = 1; k < 256; k = k + 1) begin
      sel = k; #1;
      expected = 3'bxxx;
      for (j = 7; j >= 0; j = j - 1) if (sel[j]) expected = j;
      if (code_gate !== expected || code_df !== expected || code_bh !== expected)
        err = err + 1;
    end
    $display("Exhaustive check of 255 input values: %0d errors", err);
    $display("  time | sel      | gate df  bh  | check");
    for (k = 0; k < 8; k = k + 1) begin
      sel = 8'b1 << k; #10;
      $display("%t | %b | %0d    %0d   %0d   | %s", $time, sel, code_gate, code_df,
               code_bh, (code_gate === code_bh && code_df === code_bh) ? "OK" : "MISMATCH");
    end
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 31: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 31: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
