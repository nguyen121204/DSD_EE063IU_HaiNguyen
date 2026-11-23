module moore1011 (input clk, rst, x, output z);
  localparam S0 = 3'd0, S1 = 3'd1, S10 = 3'd2,
             S101 = 3'd3, S1011 = 3'd4;
  reg [2:0] st, nx;
  always @(posedge clk or posedge rst)
    if (rst) st <= S0; else st <= nx;
  always @(*)
    case (st)
      S0:    nx = x ? S1    : S0;
      S1:    nx = x ? S1    : S10;
      S10:   nx = x ? S101  : S0;
      S101:  nx = x ? S1011 : S10;
      S1011: nx = x ? S1    : S10;
      default: nx = S0;
    endcase
  assign z = (st == S1011);
endmodule
