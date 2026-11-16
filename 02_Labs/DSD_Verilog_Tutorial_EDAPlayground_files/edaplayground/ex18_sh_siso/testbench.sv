`timescale 1ns/1ps
module tb;
  reg clk = 0, si = 0;
  reg [15:0] pattern = 16'b1011_0010_1111_0000;
  integer k;
  wire so_gate, so_df, so_bh;
  integer err = 0;
  reg     ok;

  sh_siso_gate     u_gate (.clk(clk), .si(si), .so(so_gate));
  sh_siso_dataflow u_df   (.clk(clk), .si(si), .so(so_df));
  sh_siso_behav    u_bh   (.clk(clk), .si(si), .so(so_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      // (v ^ 0) turns z into x, so x and z both count as "unknown"
      ok = (so_gate ^ 0) === (so_bh ^ 0) && (so_df ^ 0) === (so_bh ^ 0);
      if (!ok) err = err + 1;
      $display("%t | %s si=%b | tmp=%b | so: gate=%b df=%b bh=%b | %s", $time, why, si,
               u_bh.tmp, so_gate, so_df, so_bh, ok ? "OK" : "MISMATCH");
    end
  endtask

  always @(posedge clk) begin #8; check(" clk "); end

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    for (k = 0; k < 16; k = k + 1) begin   // serial pattern 1011_0010_1111_0000
      @(negedge clk) si = pattern[15-k];
    end
    repeat (2) @(negedge clk);
    $display("RESULT: %0d mismatches -> %s", err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
