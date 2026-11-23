module addsub #(parameter N = 4)
  (input [N-1:0] a, b, input m,
   output [N-1:0] s, output cout, ovf);
  wire [N-1:0] bx = b ^ {N{m}};   // invert b for a - b
  assign {cout, s} = a + bx + m;
  assign ovf = (a[N-1] == bx[N-1]) && (s[N-1] != a[N-1]);
endmodule
