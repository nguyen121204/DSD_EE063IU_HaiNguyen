`timescale 1ns/1ps
module tb;
  reg clk = 0, si = 0, ce = 1;
  reg [15:0] pattern = 16'b1011_0010_1111_0000;
  integer k;
  wire so_gate, so_df, so_bh;
  integer err = 0;
  reg     ok;

  sh_neg_ce_gate     u_gate (.clk(clk), .ce(ce), .si(si), .so(so_gate));
  sh_neg_ce_dataflow u_df   (.clk(clk), .ce(ce), .si(si), .so(so_df));
  sh_neg_ce_behav    u_bh   (.clk(clk), .ce(ce), .si(si), .so(so_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      // (v ^ 0) turns z into x, so x and z both count as "unknown"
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
    for (k = 0; k < 16; k = k + 1) begin   // change inputs on the RISING edge
      @(posedge clk) begin si = pattern[15-k]; ce = !(k == 9 || k == 10); end
    end
    repeat (2) @(posedge clk);
    $display("RESULT: %0d mismatches -> %s", err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
