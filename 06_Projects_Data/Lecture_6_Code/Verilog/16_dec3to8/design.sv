`timescale 1ns/1ps
// 3:8 decoder with enable: if en = 1 then y[a] = 1, else y = 0
module dec3to8_str(input [2:0] a, input en, output [7:0] y);
  wire [2:0] an;
  not n0(an[0], a[0]), n1(an[1], a[1]), n2(an[2], a[2]);
  and g0(y[0], en, an[2], an[1], an[0]);
  and g1(y[1], en, an[2], an[1],  a[0]);
  and g2(y[2], en, an[2],  a[1], an[0]);
  and g3(y[3], en, an[2],  a[1],  a[0]);
  and g4(y[4], en,  a[2], an[1], an[0]);
  and g5(y[5], en,  a[2], an[1],  a[0]);
  and g6(y[6], en,  a[2],  a[1], an[0]);
  and g7(y[7], en,  a[2],  a[1],  a[0]);
endmodule

module dec3to8_df(input [2:0] a, input en, output [7:0] y);
  assign y = en ? (8'b0000_0001 << a) : 8'b0000_0000;
endmodule

module dec3to8_beh(input [2:0] a, input en, output reg [7:0] y);
  always @(*) begin
    if (!en) y = 8'b0000_0000;
    else
      case (a)
        3'd0: y = 8'b0000_0001;   3'd1: y = 8'b0000_0010;
        3'd2: y = 8'b0000_0100;   3'd3: y = 8'b0000_1000;
        3'd4: y = 8'b0001_0000;   3'd5: y = 8'b0010_0000;
        3'd6: y = 8'b0100_0000;   default: y = 8'b1000_0000;
      endcase
  end
endmodule
