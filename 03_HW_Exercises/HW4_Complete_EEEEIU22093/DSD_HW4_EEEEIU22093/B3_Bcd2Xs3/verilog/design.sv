`timescale 1ns/1ps
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
// Problem B3 - BCD to Excess-3 Code Converter

module bcd2xs3_str (input wire [3:0] b, output wire [3:0] x);
  wire b2_n, b1_n, b0_n;
  wire t3a, t3b, t2a, t2b, t2c, t1a, t1b;

  not g_inv2 (b2_n, b[2]);
  not g_inv1 (b1_n, b[1]);
  not g_inv0 (b0_n, b[0]);

  // x3 = b3 + b2*b1 + b2*b0
  and g_3a (t3a, b[2], b[1]);
  and g_3b (t3b, b[2], b[0]);
  or  g_x3 (x[3], b[3], t3a, t3b);

  // x2 = b2'*b1 + b2'*b0 + b2*b1'*b0'
  and g_2a (t2a, b2_n, b[1]);
  and g_2b (t2b, b2_n, b[0]);
  and g_2c (t2c, b[2], b1_n, b0_n);
  or  g_x2 (x[2], t2a, t2b, t2c);

  // x1 = b1*b0 + b1'*b0'
  and g_1a (t1a, b[1], b[0]);
  and g_1b (t1b, b1_n, b0_n);
  or  g_x1 (x[1], t1a, t1b);

  // x0 = b0'
  buf g_x0 (x[0], b0_n);
endmodule

module bcd2xs3_df (input wire [3:0] b, output wire [3:0] x);
  assign x[3] = b[3] | (b[2] & b[1]) | (b[2] & b[0]);
  assign x[2] = (~b[2] & b[1]) | (~b[2] & b[0]) | (b[2] & ~b[1] & ~b[0]);
  assign x[1] = (b[1] & b[0]) | (~b[1] & ~b[0]);
  assign x[0] = ~b[0];
endmodule

module bcd2xs3_beh (input wire [3:0] b, output reg [3:0] x);
  always @(*) begin
    if (b <= 4'd9)
      x = b + 4'd3;
    else
      x = 4'bxxxx;
  end
endmodule
