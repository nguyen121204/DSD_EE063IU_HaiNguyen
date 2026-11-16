`timescale 1ns/1ps
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
// cells_hw4.v : leaf flip-flops allowed in structural models
module dff_r (input wire d, clk, rst, output reg q);
  always @(posedge clk or posedge rst)
    if (rst) q <= 1'b0; else q <= d;
endmodule

module dff_s (input wire d, clk, rst, output reg q);
  always @(posedge clk or posedge rst)
    if (rst) q <= 1'b1; else q <= d;
endmodule

// Gate-level 2:1 mux: s=0 -> a, s=1 -> b
module mux2_g (input wire a, b, s, output wire y);
  wire sn, w0, w1;
  not g_inv (sn, s);
  and g_a0  (w0, a, sn);
  and g_a1  (w1, b, s);
  or  g_or  (y, w0, w1);
endmodule

// Problem B5 - 4-bit LFSR (x^4 + x^3 + 1), async rst -> 0001, load > en > hold
module lfsr4_str (input wire clk, rst, load, en, input wire [3:0] d, output wire [3:0] q);
  wire fb;
  wire [3:0] m_en, d_ff;

  xor g_fb (fb, q[3], q[2]);

  // Bit 0: shift_in = fb, reset = 1
  mux2_g m0_en (.a(q[0]), .b(fb), .s(en), .y(m_en[0]));
  mux2_g m0_ld (.a(m_en[0]), .b(d[0]), .s(load), .y(d_ff[0]));
  dff_s  ff0   (.d(d_ff[0]), .clk(clk), .rst(rst), .q(q[0]));

  // Bits 1..3: shift_in = q[i-1], reset = 0
  mux2_g m1_en (.a(q[1]), .b(q[0]), .s(en), .y(m_en[1]));
  mux2_g m1_ld (.a(m_en[1]), .b(d[1]), .s(load), .y(d_ff[1]));
  dff_r  ff1   (.d(d_ff[1]), .clk(clk), .rst(rst), .q(q[1]));

  mux2_g m2_en (.a(q[2]), .b(q[1]), .s(en), .y(m_en[2]));
  mux2_g m2_ld (.a(m_en[2]), .b(d[2]), .s(load), .y(d_ff[2]));
  dff_r  ff2   (.d(d_ff[2]), .clk(clk), .rst(rst), .q(q[2]));

  mux2_g m3_en (.a(q[3]), .b(q[2]), .s(en), .y(m_en[3]));
  mux2_g m3_ld (.a(m_en[3]), .b(d[3]), .s(load), .y(d_ff[3]));
  dff_r  ff3   (.d(d_ff[3]), .clk(clk), .rst(rst), .q(q[3]));
endmodule

module lfsr4_df (input wire clk, rst, load, en, input wire [3:0] d, output reg [3:0] q);
  wire fb = q[3] ^ q[2];
  wire [3:0] q_next = load ? d : (en ? {q[2:0], fb} : q);

  always @(posedge clk or posedge rst) begin
    if (rst) q <= 4'b0001;
    else     q <= q_next;
  end
endmodule

module lfsr4_beh (input wire clk, rst, load, en, input wire [3:0] d, output reg [3:0] q);
  always @(posedge clk or posedge rst) begin
    if (rst)
      q <= 4'b0001;
    else if (load)
      q <= d;
    else if (en)
      q <= {q[2:0], q[3] ^ q[2]};
  end
endmodule
