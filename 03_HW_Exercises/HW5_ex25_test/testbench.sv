`timescale 1ns/1ps
module tb;
  reg clk = 0, si = 1, left_right = 0;
  integer k;
  wire [7:0] po_gate, po_df, po_bh;
  integer err = 0;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";
  reg     ok;

  sh_lr_gate     u_gate (.clk(clk), .si(si), .left_right(left_right), .po(po_gate));
  sh_lr_dataflow u_df   (.clk(clk), .si(si), .left_right(left_right), .po(po_df));
  sh_lr_behav    u_bh   (.clk(clk), .si(si), .left_right(left_right), .po(po_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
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
    $display("==============================================================");
    $display(" DSD HW5 | Example 25 | 8-bit Shift Register Left/Right (SIPO)");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    $display("  time | event lr si | tmp | po: gate/df/bh | check");
    for (k = 0; k < 8; k = k + 1) begin
      @(negedge clk);
      si = (8'b1001_1010 >> (7-k)) & 1;
    end
    @(negedge clk) begin left_right = 1; si = 0; end
    repeat (4) begin @(negedge clk); end
    left_right = 0;
    repeat (3) begin @(negedge clk); end
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 25: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 25: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
