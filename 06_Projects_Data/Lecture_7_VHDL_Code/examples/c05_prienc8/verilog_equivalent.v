module prienc8 (input [7:0] d,
                output reg [2:0] y, output reg valid);
  integer i;
  always @(*) begin
    y = 3'b000;  valid = 1'b0;
    for (i = 0; i < 8; i = i + 1)
      if (d[i]) begin y = i; valid = 1'b1; end
  end
endmodule
