`timescale 1ns/1ps

module dff_sr_gate (input clk, input d, input set, input rst, output q, output qn);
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

module dff_gate (input clk, input d, output q);
  wire qn;
  dff_sr_gate u (.clk(clk), .d(d), .set(1'b0), .rst(1'b0), .q(q), .qn(qn));
endmodule

module reg_gate #(parameter N = 8) (input clk, input [N-1:0] d, output [N-1:0] q);
  genvar i;
  generate for (i = 0; i < N; i = i + 1) begin : bit_
    dff_gate ff (.clk(clk), .d(d[i]), .q(q[i]));
  end endgenerate
endmodule

// ---------------- (1) Gate-level model ----------------
module sh_sipo_gate (input clk, input si, output [7:0] po);
  wire [7:0] tmp;
  reg_gate #(8) r (.clk(clk), .d({tmp[6:0], si}), .q(tmp));
  assign po = tmp;
endmodule

// ---------------- (2) Data-flow model ----------------
module sh_sipo_dataflow (input clk, input si, output [7:0] po);
  wire [7:0] tmp, m;
  assign m   = ~clk ? {tmp[6:0], si} : m;
  assign tmp =  clk ? m : tmp;
  assign po  = tmp;
endmodule

// ---------------- (3) Behavioral model ----------------
module sh_sipo_behav (input clk, input si, output [7:0] po);
  reg [7:0] tmp;
  always @(posedge clk)
  begin
    tmp <= {tmp[6:0], si};
  end
  assign po = tmp;
endmodule
