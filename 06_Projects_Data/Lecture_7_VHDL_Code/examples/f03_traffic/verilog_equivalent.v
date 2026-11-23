module traffic (input clk, rst,
                output reg [2:0] ns, ew);   // R Y G
  localparam NS_G = 2'd0, NS_Y = 2'd1,
             EW_G = 2'd2, EW_Y = 2'd3;
  reg [1:0] st, t;
  always @(posedge clk or posedge rst)
    if (rst) begin st <= NS_G; t <= 0; end
    else if ((!st[0] && t == 3) || (st[0] && t == 1)) begin
      st <= st + 1;  t <= 0;
    end else t <= t + 1;
  always @(*) begin
    ns = (st == NS_G) ? 3'b001 : (st == NS_Y) ? 3'b010 : 3'b100;
    ew = (st == EW_G) ? 3'b001 : (st == EW_Y) ? 3'b010 : 3'b100;
  end
endmodule
