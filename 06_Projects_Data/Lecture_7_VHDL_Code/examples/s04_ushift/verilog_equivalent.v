module ushift4 (input [3:0] d, input [1:0] mode,
                input sr_in, sl_in,
                input clk, rst, output reg [3:0] q);
  always @(posedge clk or posedge rst)
    if (rst) q <= 4'b0000;
    else case (mode)
      2'b01: q <= {sr_in, q[3:1]};     // shift right
      2'b10: q <= {q[2:0], sl_in};     // shift left
      2'b11: q <= d;                   // load
      default: q <= q;                 // hold
    endcase
endmodule
