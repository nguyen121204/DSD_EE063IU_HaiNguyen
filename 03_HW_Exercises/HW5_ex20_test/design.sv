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

module dff_r_gate (input clk, input d, input rst, output q);
  wire qn;
  dff_sr_gate u (.clk(clk), .d(d), .set(1'b0), .rst(rst), .q(q), .qn(qn));
endmodule

// ---------------- (1) Gate-level model ----------------
module sh_aclr_gate (input clk, input clr, input si, output so);
  wire [7:0] tmp;
  wire [7:0] sh = {tmp[6:0], si};
  genvar i;
  generate for (i = 0; i < 8; i = i + 1) begin : stage
    dff_r_gate ff (.clk(clk), .d(sh[i]), .rst(clr), .q(tmp[i]));
  end endgenerate
  buf b_so (so, tmp[7]);
endmodule

// ---------------- (2) Data-flow model ----------------
module sh_aclr_dataflow (input clk, input clr, input si, output so);
  wire [7:0] tmp, m;
  assign m   = clr ? 8'h00 : (~clk ? {tmp[6:0], si} : m);
  assign tmp = clr ? 8'h00 : ( clk ? m : tmp);
  assign so  = tmp[7];
endmodule

// ---------------- (3) Behavioral model ----------------
module sh_aclr_behav (input clk, input clr, input si, output so);
  reg [7:0] tmp;
  always @(posedge clk or posedge clr)
  begin
    if (clr)
      tmp <= 8'b00000000;
    else
      tmp <= {tmp[6:0], si};
  end
  assign so = tmp[7];
endmodule
