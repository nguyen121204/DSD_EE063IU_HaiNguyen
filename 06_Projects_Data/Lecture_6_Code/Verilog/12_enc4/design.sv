`timescale 1ns/1ps
// 4:2 encoder (exactly one input active): y = index of the active input
module enc4_str(input d0, d1, d2, d3, output y1, y0);
  or g1(y1, d2, d3);
  or g2(y0, d1, d3);
endmodule

module enc4_df(input d0, d1, d2, d3, output y1, y0);
  assign y1 = d2 | d3;
  assign y0 = d1 | d3;
endmodule

module enc4_beh(input d0, d1, d2, d3, output reg y1, y0);
  always @(*) begin
    case ({d3, d2, d1, d0})
      4'b0001: {y1, y0} = 2'b00;
      4'b0010: {y1, y0} = 2'b01;
      4'b0100: {y1, y0} = 2'b10;
      4'b1000: {y1, y0} = 2'b11;
      default: {y1, y0} = 2'b00;      // invalid input (none or several active)
    endcase
  end
endmodule
