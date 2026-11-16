`timescale 1ns/1ps

module tb;
  reg        a, b, c, d;
  reg  [1:0] s;
  wire       o_gate, o_df, o_bh;
  integer    k, err = 0;
  reg        expected;
  integer    seed = 93;
  integer    student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";

  mux4_case_gate     u_gate (.a(a), .b(b), .c(c), .d(d), .s(s), .o(o_gate));
  mux4_case_dataflow u_df   (.a(a), .b(b), .c(c), .d(d), .s(s), .o(o_df));
  mux4_case_behav    u_bh   (.a(a), .b(b), .c(c), .d(d), .s(s), .o(o_bh));

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 27 | 4-to-1 MUX Using case statement");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    $display("  time | d c b a | s  | o_gate o_df o_bh | expected | check");
    for (k = 0; k < 64; k = k + 1) begin
      {d, c, b, a, s} = k; #5;
      expected = (s == 0) ? a : (s == 1) ? b : (s == 2) ? c : d;
      if (o_gate !== expected || o_df !== expected || o_bh !== expected)
        err = err + 1;
      if ({d, c, b, a} == 4'b0110 || {d, c, b, a} == 4'b1001)
        $display("%t | %b %b %b %b | %b |   %b     %b    %b   |    %b     | %s",
                 $time, d, c, b, a, s, o_gate, o_df, o_bh, expected,
                 (o_gate === expected && o_df === expected && o_bh === expected) ? "OK" : "ERROR");
    end
    $display("Checked 64 combinations.");
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 27: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 27: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
