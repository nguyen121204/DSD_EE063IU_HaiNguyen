`timescale 1ns/1ps
// Half subtractor (a - b): diff = a ^ b, borrow = ~a & b
module half_sub_str(input a, b, output diff, borrow);
  wire a_n;
  xor g1(diff, a, b);
  not g2(a_n, a);
  and g3(borrow, a_n, b);
endmodule

module half_sub_df(input a, b, output diff, borrow);
  assign diff   =  a ^ b;
  assign borrow = ~a & b;
endmodule

module half_sub_beh(input a, b, output reg diff, borrow);
  always @(*) begin
    if (a == b)      begin diff = 1'b0; borrow = 1'b0; end
    else if (a == 1) begin diff = 1'b1; borrow = 1'b0; end
    else             begin diff = 1'b1; borrow = 1'b1; end
  end
endmodule
