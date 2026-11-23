`timescale 1ns/1ps
// 8:3 encoder (exactly one input d[n] active): y = n
module enc8_str(input [7:0] d, output [2:0] y);
  or g0(y[0], d[1], d[3], d[5], d[7]);
  or g1(y[1], d[2], d[3], d[6], d[7]);
  or g2(y[2], d[4], d[5], d[6], d[7]);
endmodule

module enc8_df(input [7:0] d, output [2:0] y);
  assign y[0] = d[1] | d[3] | d[5] | d[7];
  assign y[1] = d[2] | d[3] | d[6] | d[7];
  assign y[2] = d[4] | d[5] | d[6] | d[7];
endmodule

module enc8_beh(input [7:0] d, output reg [2:0] y);
  always @(*) begin
    case (d)
      8'b0000_0001: y = 3'd0;
      8'b0000_0010: y = 3'd1;
      8'b0000_0100: y = 3'd2;
      8'b0000_1000: y = 3'd3;
      8'b0001_0000: y = 3'd4;
      8'b0010_0000: y = 3'd5;
      8'b0100_0000: y = 3'd6;
      8'b1000_0000: y = 3'd7;
      default:      y = 3'd0;         // invalid input
    endcase
  end
endmodule
