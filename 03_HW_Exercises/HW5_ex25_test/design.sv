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

module mux2_gate (input a, input b, input s, output y);
  wire sn, t0, t1;
  not (sn, s);
  and (t0, a, sn);
  and (t1, b, s);
  or  (y, t0, t1);
endmodule

// ---------------- (1) Gate-level model ----------------
module sh_lr_gate (input clk, input si, input left_right, output [7:0] po);
  wire [7:0] tmp, dn;
  wire [7:0] shl = {tmp[6:0], si};
  wire [7:0] shr = {si, tmp[7:1]};
  genvar i;
  generate for (i = 0; i < 8; i = i + 1) begin : stage
    mux2_gate m  (.a(shl[i]), .b(shr[i]), .s(left_right), .y(dn[i]));
    dff_gate  ff (.clk(clk), .d(dn[i]), .q(tmp[i]));
  end endgenerate
  assign po = tmp;
endmodule

// ---------------- (2) Data-flow model ----------------
module sh_lr_dataflow (input clk, input si, input left_right, output [7:0] po);
  wire [7:0] tmp, dn, m;
  assign dn  = left_right ? {si, tmp[7:1]} : {tmp[6:0], si};
  assign m   = ~clk ? dn : m;
  assign tmp =  clk ? m : tmp;
  assign po  = tmp;
endmodule

// ---------------- (3) Behavioral model ----------------
module sh_lr_behav (input clk, input si, input left_right, output [7:0] po);
  reg [7:0] tmp;
  always @(posedge clk)
  begin
    if (left_right == 1'b0)
      tmp <= {tmp[6:0], si};
    else
      tmp <= {si, tmp[7:1]};
  end
  assign po = tmp;
endmodule
