`timescale 1ns/1ps
// Half adder: sum = a ^ b, carry = a & b
module half_adder_str(input a, b, output sum, carry);
  xor g1(sum, a, b);
  and g2(carry, a, b);
endmodule

module half_adder_df(input a, b, output sum, carry);
  assign sum   = a ^ b;
  assign carry = a & b;
endmodule

module half_adder_beh(input a, b, output reg sum, carry);
  always @(*) begin
    case ({a, b})
      2'b00: {carry, sum} = 2'b00;
      2'b01: {carry, sum} = 2'b01;
      2'b10: {carry, sum} = 2'b01;
      2'b11: {carry, sum} = 2'b10;
    endcase
  end
endmodule
