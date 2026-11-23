module ringjohn (input clk, rst, output reg [3:0] ring, john);
  always @(posedge clk or posedge rst)
    if (rst) begin ring <= 4'b0001; john <= 4'b0000; end
    else begin
      ring <= {ring[2:0], ring[3]};
      john <= {john[2:0], ~john[3]};
    end
endmodule
