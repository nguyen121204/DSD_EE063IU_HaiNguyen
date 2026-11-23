module gray4 (input [3:0] bin, output [3:0] gray,
              input [3:0] gin, output reg [3:0] bout);
  integer i;
  assign gray = bin ^ (bin >> 1);
  always @(*) begin
    bout[3] = gin[3];
    for (i = 2; i >= 0; i = i - 1)
      bout[i] = bout[i+1] ^ gin[i];
  end
endmodule
