module modn #(parameter N = 10)
  (input clk, rst, en, load, input [3:0] din,
   output reg [3:0] q, output tc);
  always @(posedge clk or posedge rst)
    if (rst)       q <= 0;
    else if (load) q <= din;
    else if (en)   q <= (q == N-1) ? 4'd0 : q + 1;
  assign tc = (q == N-1) && en;
endmodule
