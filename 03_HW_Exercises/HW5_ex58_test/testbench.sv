`timescale 1ns/1ps
module tb;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";
  reg        clk = 0, en = 1;
  reg  [4:0] addr = 0;
  wire [3:0] d_gate, d_df, d_bh;
  integer    k, err = 0;

  rom_ra_gate     u_gate (.clk(clk), .en(en), .addr(addr), .data(d_gate));
  rom_ra_dataflow u_df   (.clk(clk), .en(en), .addr(addr), .data(d_df));
  rom_ra_behav    u_bh   (.clk(clk), .en(en), .addr(addr), .data(d_bh));

  always #10 clk = ~clk;

  always @(posedge clk) begin
    #8;
    if (u_bh.raddr < 16 && ((d_gate ^ 0) !== (d_bh ^ 0) || (d_df ^ 0) !== (d_bh ^ 0)))
      err = err + 1;
    $display("%t | en=%b raddr=%2d | data gate=%b df=%b bh=%b | %s", $time, en, u_bh.raddr,
             d_gate, d_df, d_bh, (u_bh.raddr >= 16) ? "don't care" :
             ((d_gate ^ 0) === (d_bh ^ 0) && (d_df ^ 0) === (d_bh ^ 0)) ? "OK" : "MISMATCH");
  end

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 58 | ROM with Registered Address");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    for (k = 0; k < 16; k = k + 1) @(negedge clk) addr = k;
    @(negedge clk) begin addr = 5'd3; en = 0; end   // raddr frozen
    @(negedge clk) begin addr = 5'd20; en = 1; end  // >= 16: don't care
    @(negedge clk) addr = 5'd6;
    @(negedge clk);
    if (err == 0) $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 58: 0 mismatches -> PASS"); else $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 58: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
