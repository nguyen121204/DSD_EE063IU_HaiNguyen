`timescale 1ns/1ps
// BCD (mod-10) counter: 0, 1, ..., 9, 0, ...   tc = 1 when q = 9
module dff(input d, clk, rst, output reg q);      // leaf cell: D flip-flop
  always @(posedge clk or posedge rst)
    if (rst) q <= 1'b0; else q <= d;
endmodule

// Structural: 4 D flip-flops + next-state gates (from K-maps)
//   D0 = Q0'   D1 = Q3'Q1'Q0 + Q1Q0'   D2 = Q2 xor (Q1Q0)   D3 = Q3Q0' + Q2Q1Q0
module bcd_str(input clk, rst, output [3:0] q, output tc);
  wire [3:0] d, qn;
  wire w1, w2, w3, w4, w5;
  not n0(qn[0], q[0]), n1(qn[1], q[1]), n3(qn[3], q[3]);
  buf b0(d[0], qn[0]);
  and a1(w1, qn[3], qn[1], q[0]);
  and a2(w2, q[1], qn[0]);
  or  o1(d[1], w1, w2);
  and a3(w3, q[1], q[0]);
  xor x1(d[2], q[2], w3);
  and a4(w4, q[3], qn[0]);
  and a5(w5, q[2], q[1], q[0]);
  or  o2(d[3], w4, w5);
  and a6(tc, q[3], q[0]);            // q = 9 (1001)
  dff f0(d[0], clk, rst, q[0]);
  dff f1(d[1], clk, rst, q[1]);
  dff f2(d[2], clk, rst, q[2]);
  dff f3(d[3], clk, rst, q[3]);
endmodule

// Dataflow: next-state logic with assign + state register
module bcd_df(input clk, rst, output reg [3:0] q, output tc);
  wire [3:0] q_next;
  assign q_next = (q == 4'd9) ? 4'd0 : q + 4'd1;
  assign tc     = (q == 4'd9);
  always @(posedge clk or posedge rst)
    if (rst) q <= 4'd0; else q <= q_next;
endmodule

// Behavioral
module bcd_beh(input clk, rst, output reg [3:0] q, output tc);
  always @(posedge clk or posedge rst) begin
    if (rst)            q <= 4'd0;
    else if (q == 4'd9) q <= 4'd0;
    else                q <= q + 1;
  end
  assign tc = (q == 4'd9);
endmodule
