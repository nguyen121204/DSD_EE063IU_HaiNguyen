`timescale 1ns/1ps
// Full adder: sum = a ^ b ^ cin, cout = ab + bc + ca
module full_adder_str(input a, b, cin, output sum, cout);
  wire w1, w2, w3;
  xor g1(sum, a, b, cin);
  and g2(w1, a, b);
  and g3(w2, b, cin);
  and g4(w3, cin, a);
  or  g5(cout, w1, w2, w3);
endmodule

module full_adder_df(input a, b, cin, output sum, cout);
  assign sum  = a ^ b ^ cin;
  assign cout = (a & b) | (b & cin) | (cin & a);
endmodule

module full_adder_beh(input a, b, cin, output reg sum, cout);
  always @(*) begin
    {cout, sum} = a + b + cin;   // 2-bit result of the addition
  end
endmodule
