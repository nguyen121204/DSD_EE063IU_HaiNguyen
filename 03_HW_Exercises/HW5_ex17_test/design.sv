`timescale 1ns/1ps

module dff_sr_gate (input clk, input d, input set, input rst,
                    output q, output qn);
  wire pre_n, clr_n, n1, n2, n3, n4;
  not #1 (pre_n, set);
  not #1 (clr_n, rst);
  nand #1 g1 (n1, pre_n, n4, n2);
  nand #1 g2 (n2, n1, clr_n, clk);
  nand #1 g3 (n3, n2, clk, n4);
  nand #1 g4 (n4, n3, clr_n, d);
  nand #1 g5 (q,  pre_n, n2, qn);
  nand #1 g6 (qn, q, n3, clr_n);
endmodule

module dff_r_gate (input clk, input d, input rst, output q);
  wire qn;
  dff_sr_gate u (.clk(clk), .d(d), .set(1'b0), .rst(rst), .q(q), .qn(qn));
endmodule

module fa_gate (input a, input b, input ci, output s, output co);
  wire p, g, t;
  xor (p, a, b);
  xor (s, p, ci);
  and (g, a, b);
  and (t, p, ci);
  or  (co, g, t);
endmodule

module add_rca_gate #(parameter N = 8) (input [N-1:0] a, input [N-1:0] b, input ci,
                                        output [N-1:0] s, output co);
  wire [N:0] c;
  assign c[0] = ci;
  genvar i;
  generate for (i = 0; i < N; i = i + 1) begin : bit_
    fa_gate fa (.a(a[i]), .b(b[i]), .ci(c[i]), .s(s[i]), .co(c[i+1]));
  end endgenerate
  assign co = c[N];
endmodule

// ---------------- (1) Gate-level / structural model ----------------
module accum_gate (input clk, input clr, input [3:0] d, output [3:0] q);
  wire [3:0] sum;
  wire       co;
  add_rca_gate #(4) add (.a(q), .b(d), .ci(1'b0), .s(sum), .co(co));
  genvar i;
  generate for (i = 0; i < 4; i = i + 1) begin : slice
    dff_r_gate ff (.clk(clk), .d(sum[i]), .rst(clr), .q(q[i]));
  end endgenerate
endmodule

// ---------------- (2) Data-flow model ----------------
module accum_dataflow (input clk, input clr, input [3:0] d, output [3:0] q);
  wire [4:0] c;
  wire [3:0] s, m;
  assign c[0]   = 1'b0;
  assign s      = q ^ d ^ c[3:0];
  assign c[4:1] = (q & d) | (c[3:0] & (q ^ d));
  assign m = clr ? 4'b0000 : (~clk ? s : m);
  assign q = clr ? 4'b0000 : ( clk ? m : q);
endmodule

// ---------------- (3) Behavioral model ----------------
module accum_behav (input clk, input clr, input [3:0] d, output [3:0] q);
  reg [3:0] tmp;
  always @(posedge clk or posedge clr)
  begin
    if (clr)
      tmp <= 4'b0000;
    else
      tmp <= tmp + d;
  end
  assign q = tmp;
endmodule
