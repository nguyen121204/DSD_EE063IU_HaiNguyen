module dffe (input d, en, clk, rst, output reg q);
  always @(posedge clk or posedge rst)
    if (rst)     q <= 1'b0;
    else if (en) q <= d;
endmodule
