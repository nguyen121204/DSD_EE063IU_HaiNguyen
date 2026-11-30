`timescale 1ns/1ps
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
// Problem B2 - 3-to-8 Decoder with Enables (74HC138)

module dec138_str (input wire [2:0] a, input wire g1, g2a_n, g2b_n, output wire [7:0] y_n);
  wire g2a, g2b, en;
  wire a2_n, a1_n, a0_n;

  not g_inv_2a (g2a, g2a_n);
  not g_inv_2b (g2b, g2b_n);
  and g_en     (en, g1, g2a, g2b);

  not g_inv_a2 (a2_n, a[2]);
  not g_inv_a1 (a1_n, a[1]);
  not g_inv_a0 (a0_n, a[0]);

  nand g_y0 (y_n[0], en, a2_n, a1_n, a0_n);
  nand g_y1 (y_n[1], en, a2_n, a1_n, a[0]);
  nand g_y2 (y_n[2], en, a2_n, a[1], a0_n);
  nand g_y3 (y_n[3], en, a2_n, a[1], a[0]);
  nand g_y4 (y_n[4], en, a[2], a1_n, a0_n);
  nand g_y5 (y_n[5], en, a[2], a1_n, a[0]);
  nand g_y6 (y_n[6], en, a[2], a[1], a0_n);
  nand g_y7 (y_n[7], en, a[2], a[1], a[0]);
endmodule

module dec138_df (input wire [2:0] a, input wire g1, g2a_n, g2b_n, output wire [7:0] y_n);
  wire en = g1 & ~g2a_n & ~g2b_n;
  assign y_n = en ? ~(8'b1 << a) : 8'hFF;
endmodule

module dec138_beh (input wire [2:0] a, input wire g1, g2a_n, g2b_n, output reg [7:0] y_n);
  always @(*) begin
    y_n = 8'hFF;
    if (g1 && !g2a_n && !g2b_n)
      y_n[a] = 1'b0;
  end
endmodule
