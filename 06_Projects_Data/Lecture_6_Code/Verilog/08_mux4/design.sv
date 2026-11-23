`timescale 1ns/1ps
// 4:1 multiplexer: y = i[s], s = {s1, s0}
module mux4_str(input i0, i1, i2, i3, s1, s0, output y);
  wire s1_n, s0_n, w0, w1, w2, w3;
  not g1(s1_n, s1);
  not g2(s0_n, s0);
  and g3(w0, i0, s1_n, s0_n);
  and g4(w1, i1, s1_n, s0);
  and g5(w2, i2, s1,   s0_n);
  and g6(w3, i3, s1,   s0);
  or  g7(y, w0, w1, w2, w3);
endmodule

module mux4_df(input i0, i1, i2, i3, s1, s0, output y);
  assign y = (i0 & ~s1 & ~s0) | (i1 & ~s1 & s0) |
             (i2 &  s1 & ~s0) | (i3 &  s1 & s0);
endmodule

module mux4_beh(input i0, i1, i2, i3, s1, s0, output reg y);
  always @(*) begin
    case ({s1, s0})
      2'b00: y = i0;
      2'b01: y = i1;
      2'b10: y = i2;
      2'b11: y = i3;
    endcase
  end
endmodule
