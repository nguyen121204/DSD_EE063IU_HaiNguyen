`timescale 1ns/1ps
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module tb;
  reg  clk = 1'b0, rst = 1'b0, x = 1'b0;
  wire z_str, z_df, z_beh;
  reg  [7:0] tests [0:7];
  reg  [7:0] res_str, res_df, res_beh, exp_v, din;
  integer k, b, errors = 0;

  tc_str u1 (clk, rst, x, z_str);
  tc_df  u2 (clk, rst, x, z_df);
  tc_beh u3 (clk, rst, x, z_beh);

  always #5 clk = ~clk;

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    tests[0] = 8'h01; tests[1] = 8'h05; tests[2] = 8'h14; tests[3] = 8'h80;
    tests[4] = 8'h00; tests[5] = 8'hFF; tests[6] = 8'h6C; tests[7] = 8'h37;

    $display("DSD_HW4_EEEEIU22093_P7_V | Nguyen Hong Hai Nguyen (EEEEIU22093)");
    $display(" in(hex) | exp(hex) | str df beh | status");
    for (k = 0; k < 8; k = k + 1) begin
      din = tests[k];
      exp_v = (256 - din) % 256;
      rst = 1'b1; x = 1'b0; #2;
      @(negedge clk); rst = 1'b0;
      for (b = 0; b < 8; b = b + 1) begin
        x = din[b];
        #1; // sample Mealy output before rising clock edge
        res_str[b] = z_str;
        res_df[b]  = z_df;
        res_beh[b] = z_beh;
        @(posedge clk);
        @(negedge clk);
      end
      if (res_str === exp_v && res_df === exp_v && res_beh === exp_v)
        $display("   %02h    |    %02h    | %02h  %02h  %02h | PASS",
                 din, exp_v, res_str, res_df, res_beh);
      else begin
        $display("   %02h    |    %02h    | %02h  %02h  %02h | FAIL",
                 din, exp_v, res_str, res_df, res_beh);
        errors = errors + 1;
      end
    end
    $display("checked 8 numbers");
    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
