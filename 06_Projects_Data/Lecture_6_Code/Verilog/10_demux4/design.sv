`timescale 1ns/1ps
// 1:4 demultiplexer: input d is routed to output y[s]; other outputs are 0
module demux4_str(input d, s1, s0, output y0, y1, y2, y3);
  wire s1_n, s0_n;
  not g1(s1_n, s1);
  not g2(s0_n, s0);
  and g3(y0, d, s1_n, s0_n);
  and g4(y1, d, s1_n, s0);
  and g5(y2, d, s1,   s0_n);
  and g6(y3, d, s1,   s0);
endmodule

module demux4_df(input d, s1, s0, output y0, y1, y2, y3);
  assign y0 = d & ~s1 & ~s0;
  assign y1 = d & ~s1 &  s0;
  assign y2 = d &  s1 & ~s0;
  assign y3 = d &  s1 &  s0;
endmodule

module demux4_beh(input d, s1, s0, output reg y0, y1, y2, y3);
  always @(*) begin
    {y3, y2, y1, y0} = 4'b0000;          // default: all outputs 0
    case ({s1, s0})
      2'b00: y0 = d;
      2'b01: y1 = d;
      2'b10: y2 = d;
      2'b11: y3 = d;
    endcase
  end
endmodule
