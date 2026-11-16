`timescale 1ns/1ps

module tb;
  reg  [2:0] sel;
  wire [7:0] res_gate, res_df, res_bh;
  integer    k, err = 0;
  integer    seed = 93;
  integer    student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";

  dec8_gate     u_gate (.sel(sel), .res(res_gate));
  dec8_dataflow u_df   (.sel(sel), .res(res_df));
  dec8_behav    u_bh   (.sel(sel), .res(res_bh));

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 29 | 3-to-8 Decoder");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    $display("  time | sel | res_gate res_df   res_bh   | check");
    for (k = 0; k < 8; k = k + 1) begin
      sel = k; #10;
      if (res_gate !== res_bh || res_df !== res_bh || res_bh !== (8'b1 << k))
        err = err + 1;
      $display("%t | %b | %b %b %b | %s", $time, sel, res_gate, res_df, res_bh,
               (res_gate === res_bh && res_df === res_bh) ? "OK" : "MISMATCH");
    end
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 29: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 29: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
