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

// Bonus - Mealy Serial Two's Complementer (LSB first)
// z = x ^ q, q_next = q | x

module tc_str (input wire clk, rst, x, output wire z);
  wire q, q_next;
  xor   g_xor (z, x, q);
  or    g_or  (q_next, q, x);
  dff_r ff0   (.d(q_next), .clk(clk), .rst(rst), .q(q));
endmodule

module tc_df (input wire clk, rst, x, output wire z);
  reg  q;
  wire q_next = q | x;
  assign z = x ^ q;

  always @(posedge clk or posedge rst) begin
    if (rst) q <= 1'b0;
    else     q <= q_next;
  end
endmodule

module tc_beh (input wire clk, rst, x, output reg z);
  reg q;
  always @(*) begin
    z = x ^ q;
  end
  always @(posedge clk or posedge rst) begin
    if (rst) q <= 1'b0;
    else     q <= q | x;
  end
endmodule
