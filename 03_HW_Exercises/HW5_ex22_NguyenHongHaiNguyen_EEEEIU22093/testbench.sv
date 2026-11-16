`timescale 1ns/1ps
module tb;
  reg clk = 0, si = 0;
  reg [15:0] pattern = 16'b1100_1010_0011_0101;
  integer k;
  wire [7:0] po_gate, po_df, po_bh;
  integer err = 0;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";
  reg     ok;

  sh_sipo_gate     u_gate (.clk(clk), .si(si), .po(po_gate));
  sh_sipo_dataflow u_df   (.clk(clk), .si(si), .po(po_df));
  sh_sipo_behav    u_bh   (.clk(clk), .si(si), .po(po_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      ok = (po_gate ^ 0) === (po_bh ^ 0) && (po_df ^ 0) === (po_bh ^ 0);
      if (!ok) err = err + 1;
      $display("%t | %s si=%b | tmp=%b | po: gate=%h df=%h bh=%h | %s", $time, why, si,
               u_bh.tmp, po_gate, po_df, po_bh, ok ? "OK" : "MISMATCH");
    end
  endtask

  always @(posedge clk) begin #8; check(" clk "); end

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 22 | 8-bit Shift Register (SIPO)");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    $display("  time | event si | tmp | po: gate/df/bh | check");
    for (k = 0; k < 16; k = k + 1) begin
      @(negedge clk);
      si = pattern[15-k];
    end
    repeat (1) begin @(negedge clk); end
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 22: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 22: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
