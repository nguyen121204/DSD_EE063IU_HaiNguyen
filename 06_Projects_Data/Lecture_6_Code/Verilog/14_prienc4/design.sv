`timescale 1ns/1ps
// 4:2 priority encoder: d3 has the highest priority; v = 1 if any input is 1
module prienc4_str(input d0, d1, d2, d3, output y1, y0, v);
  wire d2_n, w;
  or  g1(y1, d2, d3);                   // y1 = d3 + d2
  not g2(d2_n, d2);
  and g3(w, d1, d2_n);
  or  g4(y0, d3, w);                    // y0 = d3 + d1.d2'
  or  g5(v, d0, d1, d2, d3);            // valid
endmodule

module prienc4_df(input d0, d1, d2, d3, output y1, y0, v);
  assign y1 = d3 | d2;
  assign y0 = d3 | (d1 & ~d2);
  assign v  = d0 | d1 | d2 | d3;
endmodule

module prienc4_beh(input d0, d1, d2, d3, output reg y1, y0, v);
  always @(*) begin
    v = 1'b1;
    if      (d3) {y1, y0} = 2'b11;
    else if (d2) {y1, y0} = 2'b10;
    else if (d1) {y1, y0} = 2'b01;
    else if (d0) {y1, y0} = 2'b00;
    else begin   {y1, y0} = 2'b00; v = 1'b0; end
  end
endmodule
