`timescale 1ns/1ps
module tb;
  reg clk = 0, si = 0, clr = 1;
  reg [15:0] pattern = 16'b1111_1111_1010_0000;
  integer k;
  wire so_gate, so_df, so_bh;
  integer err = 0;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";
  reg     ok;

  sh_aclr_gate     u_gate (.clk(clk), .clr(clr), .si(si), .so(so_gate));
  sh_aclr_dataflow u_df   (.clk(clk), .clr(clr), .si(si), .so(so_df));
  sh_aclr_behav    u_bh   (.clk(clk), .clr(clr), .si(si), .so(so_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      ok = (so_gate ^ 0) === (so_bh ^ 0) && (so_df ^ 0) === (so_bh ^ 0);
      if (!ok) err = err + 1;
      $display("%t | %s clr=%b si=%b | tmp=%b | so: gate=%b df=%b bh=%b | %s", $time, why, clr, si,
               u_bh.tmp, so_gate, so_df, so_bh, ok ? "OK" : "MISMATCH");
    end
  endtask

  always @(posedge clk) begin #8; check(" clk "); end

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 20 | 8-bit Shift Register async clear (SISO)");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    $display("  time | event clr si | tmp | so: gate/df/bh | check");
    #15 clr = 0;
    for (k = 0; k < 12; k = k + 1) begin
      @(negedge clk);
      si = pattern[15-k];
    end
    #4 clr = 1; #5 check("async");
    #2 clr = 0;
    repeat (4) begin @(negedge clk); end
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 20: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 20: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
