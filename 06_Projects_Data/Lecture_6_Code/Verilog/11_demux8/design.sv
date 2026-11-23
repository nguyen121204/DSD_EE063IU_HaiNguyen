`timescale 1ns/1ps
// 1:8 demultiplexer: y[s] = d, all other outputs 0
module demux8_str(input d, input [2:0] s, output [7:0] y);
  wire [2:0] sn;
  not n0(sn[0], s[0]), n1(sn[1], s[1]), n2(sn[2], s[2]);
  and a0(y[0], d, sn[2], sn[1], sn[0]);
  and a1(y[1], d, sn[2], sn[1],  s[0]);
  and a2(y[2], d, sn[2],  s[1], sn[0]);
  and a3(y[3], d, sn[2],  s[1],  s[0]);
  and a4(y[4], d,  s[2], sn[1], sn[0]);
  and a5(y[5], d,  s[2], sn[1],  s[0]);
  and a6(y[6], d,  s[2],  s[1], sn[0]);
  and a7(y[7], d,  s[2],  s[1],  s[0]);
endmodule

module demux8_df(input d, input [2:0] s, output [7:0] y);
  assign y = {7'b0000000, d} << s;       // shift d into position s
endmodule

module demux8_beh(input d, input [2:0] s, output reg [7:0] y);
  always @(*) begin
    y    = 8'b0000_0000;
    y[s] = d;
  end
endmodule
