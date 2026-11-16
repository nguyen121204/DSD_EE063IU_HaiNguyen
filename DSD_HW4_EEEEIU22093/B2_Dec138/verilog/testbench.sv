`timescale 1ns/1ps
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module tb;
  reg  [2:0] a;
  reg        g1, g2a_n, g2b_n;
  wire [7:0] y_str, y_df, y_beh;
  reg  [7:0] exp_y;
  integer k, b, errors = 0;
  reg en;

  dec138_str u1 (a, g1, g2a_n, g2b_n, y_str);
  dec138_df  u2 (a, g1, g2a_n, g2b_n, y_df);
  dec138_beh u3 (a, g1, g2a_n, g2b_n, y_beh);

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("DSD_HW4_EEEEIU22093_P2_V | Nguyen Hong Hai Nguyen (EEEEIU22093)");
    $display(" g1 g2a g2b  a  |  exp_y   |  y_str    y_df     y_beh   | status");
    for (k = 0; k < 64; k = k + 1) begin
      {g1, g2a_n, g2b_n, a} = k[5:0];
      #10;
      en = g1 & ~g2a_n & ~g2b_n;
      for (b = 0; b < 8; b = b + 1) begin
        exp_y[b] = ~(en && (a == b[2:0]));
      end
      if (y_str === exp_y && y_df === exp_y && y_beh === exp_y) begin
        if (en || k == 0 || k == 8 || k == 16 || k == 40 || k == 48)
          $display("  %b  %b   %b  %b | %b | %b %b %b | PASS",
                   g1, g2a_n, g2b_n, a, exp_y, y_str, y_df, y_beh);
      end else begin
        $display("  %b  %b   %b  %b | %b | %b %b %b | FAIL",
                 g1, g2a_n, g2b_n, a, exp_y, y_str, y_df, y_beh);
        errors = errors + 1;
      end
    end
    $display("checked 64 input combinations");
    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
