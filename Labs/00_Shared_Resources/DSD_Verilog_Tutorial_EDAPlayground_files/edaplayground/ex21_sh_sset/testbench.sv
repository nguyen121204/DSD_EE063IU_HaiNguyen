`timescale 1ns/1ps
module tb;
  reg clk = 0, si = 0, s = 1;
  reg [15:0] pattern = 16'b0000_0000_0101_1000;
  integer k;
  wire so_gate, so_df, so_bh;
  integer err = 0;
  reg     ok;

  sh_sset_gate     u_gate (.clk(clk), .s(s), .si(si), .so(so_gate));
  sh_sset_dataflow u_df   (.clk(clk), .s(s), .si(si), .so(so_df));
  sh_sset_behav    u_bh   (.clk(clk), .s(s), .si(si), .so(so_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      // (v ^ 0) turns z into x, so x and z both count as "unknown"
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
    @(negedge clk) s = 0;                   // register = FF after first edge
    for (k = 0; k < 12; k = k + 1) begin
      @(negedge clk) si = pattern[15-k];
    end
    s = 1;                                  // synchronous set again
    @(negedge clk) s = 0;
    repeat (2) @(negedge clk);
    $display("RESULT: %0d mismatches -> %s", err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
