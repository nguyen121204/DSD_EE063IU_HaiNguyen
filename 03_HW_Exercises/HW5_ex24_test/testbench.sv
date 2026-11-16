`timescale 1ns/1ps
module tb;
  reg clk = 0, si = 0, sload = 1;
  reg [7:0] d = 8'hB4;
  wire so_gate, so_df, so_bh;
  integer err = 0;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";
  reg     ok;

  sh_sload_gate     u_gate (.clk(clk), .sload(sload), .si(si), .d(d), .so(so_gate));
  sh_sload_dataflow u_df   (.clk(clk), .sload(sload), .si(si), .d(d), .so(so_df));
  sh_sload_behav    u_bh   (.clk(clk), .sload(sload), .si(si), .d(d), .so(so_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      ok = (so_gate ^ 0) === (so_bh ^ 0) && (so_df ^ 0) === (so_bh ^ 0);
      if (!ok) err = err + 1;
      $display("%t | %s sload=%b d=%h | tmp=%b | so: gate=%b df=%b bh=%b | %s", $time, why, sload, d,
               u_bh.tmp, so_gate, so_df, so_bh, ok ? "OK" : "MISMATCH");
    end
  endtask

  always @(posedge clk) begin #8; check(" clk "); end

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 24 | 8-bit Shift Register sync load (PISO)");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    $display("  time | event sload d | tmp | so: gate/df/bh | check");
    @(negedge clk) sload = 0;
    repeat (7) begin @(negedge clk); end
    d = 8'h5A; sload = 1;
    @(negedge clk) sload = 0;
    repeat (8) begin @(negedge clk); end
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 24: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 24: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
