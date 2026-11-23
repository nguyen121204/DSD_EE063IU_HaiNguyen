module busmux (input [3:0] a, b, input en_a, en_b,
               output [3:0] y);
  assign y = en_a ? a : 4'bzzzz;       // driver 1
  assign y = en_b ? b : 4'bzzzz;   // driver 2: wire resolves
endmodule
