`timescale 1ns/1ps
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module tb;
  reg  a, b, bin;
  wire d_str, d_df, d_beh, bo_str, bo_df, bo_beh;
  reg  [1:0] e;
  integer n, errors = 0;

  full_sub_str u1 (a, b, bin, d_str, bo_str);
  full_sub_df  u2 (a, b, bin, d_df,  bo_df);
  full_sub_beh u3 (a, b, bin, d_beh, bo_beh);

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("DSD_HW4_EEEEIU22093_P0_V | Nguyen Hong Hai Nguyen (EEEEIU22093)");
    $display(" a b bin | diff(s d b) bout(s d b)");
    for (n = 0; n < 8; n = n + 1) begin
      {a, b, bin} = n[2:0];
      #10;
      e = {1'b0, a} - {1'b0, b} - {1'b0, bin};
      if ({bo_str, d_str} === e && {bo_df, d_df} === e && {bo_beh, d_beh} === e)
        $display(" %b %b  %b  |    %b%b%b        %b%b%b      PASS", a, b, bin,
                 d_str, d_df, d_beh, bo_str, bo_df, bo_beh);
      else begin
        $display(" %b %b  %b  |    %b%b%b        %b%b%b      FAIL (expected diff=%b bout=%b)",
                 a, b, bin, d_str, d_df, d_beh, bo_str, bo_df, bo_beh, e[0], e[1]);
        errors = errors + 1;
      end
    end
    $display("checked 8 input combinations");
    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
