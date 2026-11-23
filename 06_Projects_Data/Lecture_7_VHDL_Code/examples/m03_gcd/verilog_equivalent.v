module gcd (input clk, rst, start, input [7:0] a_in, b_in,
            output [7:0] result, output done);
  localparam IDLE = 2'd0, CALC = 2'd1, FIN = 2'd2;
  reg [1:0] st;
  reg [7:0] x, y;
  always @(posedge clk or posedge rst)
    if (rst) begin st <= IDLE; x <= 0; y <= 0; end
    else case (st)
      IDLE, FIN: if (start) begin
                   x <= a_in;  y <= b_in;  st <= CALC;
                 end
      CALC: if      (x > y) x <= x - y;
            else if (y > x) y <= y - x;
            else            st <= FIN;
    endcase
  assign result = x;
  assign done = (st == FIN);
endmodule
