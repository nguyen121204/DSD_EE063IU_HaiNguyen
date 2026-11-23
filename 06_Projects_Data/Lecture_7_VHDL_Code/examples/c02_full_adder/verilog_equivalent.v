module full_adder (input a, b, cin, output reg s, cout);
  always @(*)
    {cout, s} = a + b + cin;     // 2-bit result
endmodule
