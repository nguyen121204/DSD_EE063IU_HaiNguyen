`timescale 1ns/1ps
// 2:1 multiplexer: y = s ? i1 : i0
module mux2_str(input i0, i1, s, output y);
  wire s_n, w0, w1;
  not g1(s_n, s);
  and g2(w0, i0, s_n);
  and g3(w1, i1, s);
  or  g4(y, w0, w1);
endmodule

module mux2_df(input i0, i1, s, output y);
  assign y = (i0 & ~s) | (i1 & s);     // or: assign y = s ? i1 : i0;
endmodule

module mux2_beh(input i0, i1, s, output reg y);
  always @(*) begin
    if (s == 1'b0) y = i0;
    else           y = i1;
  end
endmodule
