`timescale 1ns/1ps
// 8:1 multiplexer: y = i[s], s = 3-bit select
module mux8_str(input [7:0] i, input [2:0] s, output y);
  wire [2:0] sn;
  wire [7:0] w;
  not n0(sn[0], s[0]), n1(sn[1], s[1]), n2(sn[2], s[2]);
  and a0(w[0], i[0], sn[2], sn[1], sn[0]);
  and a1(w[1], i[1], sn[2], sn[1],  s[0]);
  and a2(w[2], i[2], sn[2],  s[1], sn[0]);
  and a3(w[3], i[3], sn[2],  s[1],  s[0]);
  and a4(w[4], i[4],  s[2], sn[1], sn[0]);
  and a5(w[5], i[5],  s[2], sn[1],  s[0]);
  and a6(w[6], i[6],  s[2],  s[1], sn[0]);
  and a7(w[7], i[7],  s[2],  s[1],  s[0]);
  or  o1(y, w[0], w[1], w[2], w[3], w[4], w[5], w[6], w[7]);
endmodule

module mux8_df(input [7:0] i, input [2:0] s, output y);
  assign y = i[s];                       // vector indexing
endmodule

module mux8_beh(input [7:0] i, input [2:0] s, output reg y);
  always @(*) begin
    case (s)
      3'd0: y = i[0];   3'd1: y = i[1];
      3'd2: y = i[2];   3'd3: y = i[3];
      3'd4: y = i[4];   3'd5: y = i[5];
      3'd6: y = i[6];   default: y = i[7];
    endcase
  end
endmodule
