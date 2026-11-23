module mult4 (input [3:0] a, b, output reg [7:0] p);
  integer i;
  always @(*) begin                    // shift-and-add
    p = 8'd0;
    for (i = 0; i < 4; i = i + 1)
      if (b[i]) p = p + ({4'b0, a} << i);
  end
endmodule
