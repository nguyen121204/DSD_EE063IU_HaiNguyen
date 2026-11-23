`timescale 1ns/1ps
// Full subtractor (a - b - bin): diff = a ^ b ^ bin
//                                bout = ~a&b | ~(a^b)&bin
module full_sub_str(input a, b, bin, output diff, bout);
  wire x1, a_n, x1_n, w1, w2;
  xor g1(x1, a, b);        // first half subtractor
  not g2(a_n, a);
  and g3(w1, a_n, b);
  xor g4(diff, x1, bin);   // second half subtractor
  not g5(x1_n, x1);
  and g6(w2, x1_n, bin);
  or  g7(bout, w1, w2);
endmodule

module full_sub_df(input a, b, bin, output diff, bout);
  assign diff = a ^ b ^ bin;
  assign bout = (~a & b) | (~(a ^ b) & bin);
endmodule

module full_sub_beh(input a, b, bin, output reg diff, bout);
  always @(*) begin
    case ({a, b, bin})
      3'b000: {bout, diff} = 2'b00;
      3'b001: {bout, diff} = 2'b11;
      3'b010: {bout, diff} = 2'b11;
      3'b011: {bout, diff} = 2'b10;
      3'b100: {bout, diff} = 2'b01;
      3'b101: {bout, diff} = 2'b00;
      3'b110: {bout, diff} = 2'b00;
      3'b111: {bout, diff} = 2'b11;
    endcase
  end
endmodule
