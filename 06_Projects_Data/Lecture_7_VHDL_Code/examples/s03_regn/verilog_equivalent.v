module regn #(parameter N = 8)
  (input [N-1:0] d, input load, clr, clk, rst,
   output reg [N-1:0] q);
  always @(posedge clk or posedge rst)
    if (rst)       q <= 0;
    else if (clr)  q <= 0;
    else if (load) q <= d;
endmodule
