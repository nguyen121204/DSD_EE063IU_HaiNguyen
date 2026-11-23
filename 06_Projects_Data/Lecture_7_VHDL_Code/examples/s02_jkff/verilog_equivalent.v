module jkff (input j, k, clk, rst, output reg q, output qn);
  always @(posedge clk or posedge rst)
    if (rst) q <= 1'b0;
    else case ({j, k})
      2'b00: q <= q;
      2'b01: q <= 1'b0;
      2'b10: q <= 1'b1;
      2'b11: q <= ~q;
    endcase
  assign qn = ~q;
endmodule
