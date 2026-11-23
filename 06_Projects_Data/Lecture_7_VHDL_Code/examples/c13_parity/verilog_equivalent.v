module parity #(parameter N = 8)
  (input [N-1:0] d, input pin, output par, err);
  assign par = ^d;                     // reduction XOR
  assign err = par ^ pin;
endmodule
