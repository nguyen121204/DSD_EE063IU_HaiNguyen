`timescale 1ns/1ps
// 4-bit ripple-carry adder: {cout, sum} = a + b + cin
module full_adder(input a, b, cin, output sum, cout);   // building block
  assign sum  = a ^ b ^ cin;
  assign cout = (a & b) | (b & cin) | (cin & a);
endmodule

module rca4_str(input [3:0] a, b, input cin, output [3:0] sum, output cout);
  wire c1, c2, c3;                       // internal carries
  full_adder fa0(a[0], b[0], cin, sum[0], c1);
  full_adder fa1(a[1], b[1], c1,  sum[1], c2);
  full_adder fa2(a[2], b[2], c2,  sum[2], c3);
  full_adder fa3(a[3], b[3], c3,  sum[3], cout);
endmodule

module rca4_df(input [3:0] a, b, input cin, output [3:0] sum, output cout);
  assign {cout, sum} = a + b + cin;
endmodule

module rca4_beh(input [3:0] a, b, input cin, output reg [3:0] sum, output reg cout);
  reg c;  integer i;
  always @(*) begin
    c = cin;
    for (i = 0; i < 4; i = i + 1) begin
      sum[i] = a[i] ^ b[i] ^ c;
      c      = (a[i] & b[i]) | (b[i] & c) | (c & a[i]);
    end
    cout = c;
  end
endmodule
