`timescale 1ns/1ps
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module tb;
  reg  clk = 1'b0, rst = 1'b0, x = 1'b0;
  wire z_str, z_df, z_beh;
  reg  [23:0] stream = 24'b1101_1011_0101_1101_1100_1101;
  reg  [3:0]  hist;
  reg         exp_z;
  integer i, det_cnt = 0, errors = 0;

  det1101_str u1 (clk, rst, x, z_str);
  det1101_df  u2 (clk, rst, x, z_df);
  det1101_beh u3 (clk, rst, x, z_beh);

  always #5 clk = ~clk;

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("DSD_HW4_EEEEIU22093_P6_V | Nguyen Hong Hai Nguyen (EEEEIU22093)");
    $display("bit | x | hist | exp | str df beh | status");

    rst = 1'b1; hist = 4'b0000; #2;
    @(negedge clk); rst = 1'b0;

    for (i = 23; i >= 0; i = i - 1) begin
      x = stream[i];
      @(posedge clk);
      hist = {hist[2:0], x};
      exp_z = (hist == 4'b1101);
      if (exp_z) det_cnt = det_cnt + 1;
      @(negedge clk);
      if (z_str === exp_z && z_df === exp_z && z_beh === exp_z)
        $display(" %2d | %b | %b |  %b  |  %b  %b   %b  | PASS",
                 23 - i, x, hist, exp_z, z_str, z_df, z_beh);
      else begin
        $display(" %2d | %b | %b |  %b  |  %b  %b   %b  | FAIL",
                 23 - i, x, hist, exp_z, z_str, z_df, z_beh);
        errors = errors + 1;
      end
    end

    $display("Total detections = %0d (expected 5)", det_cnt);
    if (det_cnt != 5) errors = errors + 1;
    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
