`timescale 1ns/1ps
// 2:4 decoder: exactly one output is 1, d[{a1,a0}] = 1
module dec2to4_str(input a1, a0, output d0, d1, d2, d3);
  wire a1_n, a0_n;
  not g1(a1_n, a1);
  not g2(a0_n, a0);
  and g3(d0, a1_n, a0_n);
  and g4(d1, a1_n, a0);
  and g5(d2, a1,   a0_n);
  and g6(d3, a1,   a0);
endmodule

module dec2to4_df(input a1, a0, output d0, d1, d2, d3);
  assign d0 = ~a1 & ~a0;
  assign d1 = ~a1 &  a0;
  assign d2 =  a1 & ~a0;
  assign d3 =  a1 &  a0;
endmodule

module dec2to4_beh(input a1, a0, output reg d0, d1, d2, d3);
  always @(*) begin
    case ({a1, a0})
      2'b00: {d3, d2, d1, d0} = 4'b0001;
      2'b01: {d3, d2, d1, d0} = 4'b0010;
      2'b10: {d3, d2, d1, d0} = 4'b0100;
      2'b11: {d3, d2, d1, d0} = 4'b1000;
    endcase
  end
endmodule
