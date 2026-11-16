`timescale 1ns/1ps
module tb;
  reg clk = 1, si = 0, ce = 1;
  reg [15:0] pattern = 16'b1011_0010_1111_0000;
  integer k;
  wire so_gate, so_df, so_bh;
  integer err = 0;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";
  reg     ok;

  sh_neg_ce_gate     u_gate (.clk(clk), .ce(ce), .si(si), .so(so_gate));
  sh_neg_ce_dataflow u_df   (.clk(clk), .ce(ce), .si(si), .so(so_df));
  sh_neg_ce_behav    u_bh   (.clk(clk), .ce(ce), .si(si), .so(so_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      ok = (so_gate ^ 0) === (so_bh ^ 0) && (so_df ^ 0) === (so_bh ^ 0);
      if (!ok) err = err + 1;
      $display("%t | %s ce=%b si=%b | tmp=%b | so: gate=%b df=%b bh=%b | %s", $time, why, ce, si,
               u_bh.tmp, so_gate, so_df, so_bh, ok ? "OK" : "MISMATCH");
    end
  endtask

  always @(negedge clk) begin #8; check(" clk "); end

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 19 | 8-bit Shift Register Neg-Edge CE (SISO)");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    $display("  time | event ce si | tmp | so: gate/df/bh | check");
    for (k = 0; k < 16; k = k + 1) begin
      @(posedge clk);
      si = pattern[15-k];
      ce = !(k == 9 || k == 10);
    end
    repeat (2) begin @(posedge clk); end
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 19: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 19: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
