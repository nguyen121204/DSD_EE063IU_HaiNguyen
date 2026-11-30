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

// Problem B6 - Moore "1101" Overlapping Sequence Detector

// Structural: one-hot encoding (s0 resets to 1, s1..s4 reset to 0)
module det1101_str (input wire clk, rst, x, output wire z);
  wire x_n;
  wire s0, s1, s2, s3, s4;
  wire any0, any2;
  wire n0, n1, n2, n3, n4;

  not g_inv (x_n, x);

  or  g_or0 (any0, s0, s1, s3, s4);
  and g_n0  (n0, x_n, any0);

  and g_n1  (n1, x, s0);

  or  g_or2 (any2, s1, s2, s4);
  and g_n2  (n2, x, any2);

  and g_n3  (n3, x_n, s2);
  and g_n4  (n4, x, s3);

  dff_s ff0 (.d(n0), .clk(clk), .rst(rst), .q(s0));
  dff_r ff1 (.d(n1), .clk(clk), .rst(rst), .q(s1));
  dff_r ff2 (.d(n2), .clk(clk), .rst(rst), .q(s2));
  dff_r ff3 (.d(n3), .clk(clk), .rst(rst), .q(s3));
  dff_r ff4 (.d(n4), .clk(clk), .rst(rst), .q(s4));

  buf g_out (z, s4);
endmodule

// Dataflow: binary encoding S0=000 .. S4=100
module det1101_df (input wire clk, rst, x, output wire z);
  reg  [2:0] st;
  wire [2:0] st_next = (st == 3'd0) ? (x ? 3'd1 : 3'd0) :
                       (st == 3'd1) ? (x ? 3'd2 : 3'd0) :
                       (st == 3'd2) ? (x ? 3'd2 : 3'd3) :
                       (st == 3'd3) ? (x ? 3'd4 : 3'd0) :
                       (st == 3'd4) ? (x ? 3'd2 : 3'd0) : 3'd0;

  always @(posedge clk or posedge rst) begin
    if (rst) st <= 3'd0;
    else     st <= st_next;
  end

  assign z = (st == 3'd4);
endmodule

// Behavioral: two always blocks
module det1101_beh (input wire clk, rst, x, output reg z);
  localparam [2:0] S0 = 3'd0, S1 = 3'd1, S2 = 3'd2, S3 = 3'd3, S4 = 3'd4;
  reg [2:0] st, st_next;

  always @(posedge clk or posedge rst) begin
    if (rst) st <= S0;
    else     st <= st_next;
  end

  always @(*) begin
    case (st)
      S0:      st_next = x ? S1 : S0;
      S1:      st_next = x ? S2 : S0;
      S2:      st_next = x ? S2 : S3;
      S3:      st_next = x ? S4 : S0;
      S4:      st_next = x ? S2 : S0;
      default: st_next = S0;
    endcase
    z = (st == S4);
  end
endmodule
