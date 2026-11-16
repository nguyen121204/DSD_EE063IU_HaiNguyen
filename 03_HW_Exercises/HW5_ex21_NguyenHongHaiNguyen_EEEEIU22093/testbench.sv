`timescale 1ns/1ps
module tb;
  reg clk = 0, si = 0, s = 1;
  reg [15:0] pattern = 16'b0000_0000_0101_1000;
  integer k;
  wire so_gate, so_df, so_bh;
  integer err = 0;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";
  reg     ok;

  sh_sset_gate     u_gate (.clk(clk), .s(s), .si(si), .so(so_gate));
  sh_sset_dataflow u_df   (.clk(clk), .s(s), .si(si), .so(so_df));
  sh_sset_behav    u_bh   (.clk(clk), .s(s), .si(si), .so(so_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      ok = (so_gate ^ 0) === (so_bh ^ 0) && (so_df ^ 0) === (so_bh ^ 0);
      if (!ok) err = err + 1;
      $display("%t | %s s=%b si=%b | tmp=%b | so: gate=%b df=%b bh=%b | %s", $time, why, s, si,
               u_bh.tmp, so_gate, so_df, so_bh, ok ? "OK" : "MISMATCH");
    end
  endtask

  always @(posedge clk) begin #8; check(" clk "); end

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 21 | 8-bit Shift Register sync set (SISO)");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    $display("  time | event s si | tmp | so: gate/df/bh | check");
    @(negedge clk) s = 0;
    for (k = 0; k < 12; k = k + 1) begin
      @(negedge clk) si = pattern[15-k];
    end
    s = 1;
    @(negedge clk) s = 0;
    repeat (2) begin @(negedge clk); end
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 21: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 21: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
