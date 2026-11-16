`timescale 1ns/1ps

module ha_gate (input a, input b, output s, output c);
  xor (s, a, b);
  and (c, a, b);
endmodule

module fa_gate (input a, input b, input ci, output s, output co);
  wire s1, c1, c2;
  ha_gate h1 (.a(a), .b(b), .s(s1), .c(c1));
  ha_gate h2 (.a(s1), .b(ci), .s(s), .c(c2));
  or (co, c1, c2);
endmodule

module add_rca_gate #(parameter N = 8) (input [N-1:0] a, input [N-1:0] b, input ci, output [N-1:0] s, output co);
  wire [N:0] c;
  assign c[0] = ci;
  assign co = c[N];
  genvar i;
  generate for (i = 0; i < N; i = i + 1) begin : stage
    fa_gate f (.a(a[i]), .b(b[i]), .ci(c[i]), .s(s[i]), .co(c[i+1]));
  end endgenerate
endmodule

// ---------------- (1) Gate-level / structural model ----------------
module addsub_gate (input [7:0] a, input [7:0] b, input oper, output [7:0] res);
  wire [7:0] bx;
  wire       co;
  genvar i;
  generate for (i = 0; i < 8; i = i + 1) begin : inv
    xor x (bx[i], b[i], oper);
  end endgenerate
  add_rca_gate #(8) rca (.a(a), .b(bx), .ci(oper), .s(res), .co(co));
endmodule

// ---------------- (2) Data-flow model ----------------
module addsub_dataflow (input [7:0] a, input [7:0] b, input oper, output [7:0] res);
  assign res = a + (b ^ {8{oper}}) + oper;
endmodule

// ---------------- (3) Behavioral model ----------------
module addsub_behav (input [7:0] a, input [7:0] b, input oper, output reg [7:0] res);
  always @(a or b or oper)
  begin
    if (oper == 1'b0)
      res = a + b;
    else
      res = a - b;
  end
endmodule
