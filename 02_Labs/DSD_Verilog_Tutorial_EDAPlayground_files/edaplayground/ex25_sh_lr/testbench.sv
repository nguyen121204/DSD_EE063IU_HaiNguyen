`timescale 1ns/1ps
module tb;
  reg clk = 0, si = 1, left_right = 0;
  integer k;
  wire [7:0] po_gate, po_df, po_bh;
  integer err = 0;
  reg     ok;

  sh_lr_gate     u_gate (.clk(clk), .si(si), .left_right(left_right), .po(po_gate));
  sh_lr_dataflow u_df   (.clk(clk), .si(si), .left_right(left_right), .po(po_df));
  sh_lr_behav    u_bh   (.clk(clk), .si(si), .left_right(left_right), .po(po_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      // (v ^ 0) turns z into x, so x and z both count as "unknown"
      ok = (po_gate ^ 0) === (po_bh ^ 0) && (po_df ^ 0) === (po_bh ^ 0);
      if (!ok) err = err + 1;
      $display("%t | %s lr=%b si=%b | tmp=%b | po: gate=%b df=%b bh=%b | %s", $time, why, left_right, si,
               u_bh.tmp, po_gate, po_df, po_bh, ok ? "OK" : "MISMATCH");
    end
  endtask

  always @(posedge clk) begin #8; check(" clk "); end

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    for (k = 0; k < 8; k = k + 1)           // fill with 1,0,0,1,1,0,1,0
      @(negedge clk) si = (8'b1001_1010 >> (7-k)) & 1;
    @(negedge clk) begin left_right = 1; si = 0; end   // shift right x4
    repeat (4) @(negedge clk);
    left_right = 0;                         // shift left x3
    repeat (3) @(negedge clk);
    $display("RESULT: %0d mismatches -> %s", err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
