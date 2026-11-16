`timescale 1ns/1ps

module mux2_gate (input a, input b, input s, output y);
  wire sn, t0, t1;
  not (sn, s);
  and (t0, a, sn);
  and (t1, b, s);
  or  (y, t0, t1);
endmodule

module mux2_bus_gate #(parameter N = 8) (input [N-1:0] a, input [N-1:0] b, input s, output [N-1:0] y);
  genvar i;
  generate for (i = 0; i < N; i = i + 1) begin : bit_mux
    mux2_gate m (.a(a[i]), .b(b[i]), .s(s), .y(y[i]));
  end endgenerate
endmodule

// ---------------- (1) Gate-level / structural model ----------------
module lshift_gate (input [7:0] di, input [1:0] sel, output [7:0] so);
  wire [7:0] st1;
  mux2_bus_gate #(8) s1 (.a(di),  .b({di[6:0],  1'b0}),  .s(sel[0]), .y(st1));
  mux2_bus_gate #(8) s2 (.a(st1), .b({st1[5:0], 2'b00}), .s(sel[1]), .y(so));
endmodule

// ---------------- (2) Data-flow model ----------------
module lshift_dataflow (input [7:0] di, input [1:0] sel, output [7:0] so);
  wire [7:0] st1;
  assign st1 = sel[0] ? {di[6:0], 1'b0} : di;
  assign so  = sel[1] ? {st1[5:0], 2'b00} : st1;
endmodule

// ---------------- (3) Behavioral model ----------------
module lshift_behav (input [7:0] di, input [1:0] sel, output reg [7:0] so);
  always @(di or sel)
  begin
    case (sel)
      2'b00   : so = di;
      2'b01   : so = di << 1;
      2'b10   : so = di << 2;
      default : so = di << 3;
    endcase
  end
endmodule
