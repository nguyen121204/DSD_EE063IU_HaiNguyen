module mealy1011 (input clk, rst, x, output z);
  localparam A = 2'd0, B = 2'd1, C = 2'd2, D = 2'd3;
  reg [1:0] st, nx;
  always @(posedge clk or posedge rst)
    if (rst) st <= A; else st <= nx;
  always @(*)
    case (st)
      A: nx = x ? B : A;
      B: nx = x ? B : C;
      C: nx = x ? D : A;
      D: nx = x ? B : C;
    endcase
  assign z = (st == D) && x;         // Mealy: state AND input
endmodule
