`timescale 1ns/1ps
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module tb;
  reg  [3:0] b;
  wire [3:0] x_str, x_df, x_beh;
  reg  [3:0] exp_x;
  integer i, errors = 0;

  bcd2xs3_str u1 (b, x_str);
  bcd2xs3_df  u2 (b, x_df);
  bcd2xs3_beh u3 (b, x_beh);

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("DSD_HW4_EEEEIU22093_P3_V | Nguyen Hong Hai Nguyen (EEEEIU22093)");
    $display(" dec   b   | exp  | str  df   beh  | status");
    for (i = 0; i < 16; i = i + 1) begin
      b = i[3:0];
      #10;
      if (i <= 9) begin
        exp_x = i[3:0] + 4'd3;
        if (x_str === exp_x && x_df === exp_x && x_beh === exp_x)
          $display(" %2d  %b | %b | %b %b %b | PASS", i, b, exp_x, x_str, x_df, x_beh);
        else begin
          $display(" %2d  %b | %b | %b %b %b | FAIL", i, b, exp_x, x_str, x_df, x_beh);
          errors = errors + 1;
        end
      end else begin
        $display(" %2d  %b | ---- | %b %b %b | don't care", i, b, x_str, x_df, x_beh);
      end
    end
    $display("checked 10 valid BCD inputs (10..15 printed as don't care)");
    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
