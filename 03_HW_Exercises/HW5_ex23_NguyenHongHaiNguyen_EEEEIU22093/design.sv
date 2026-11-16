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

// ---------------- (1) Gate-level model ----------------
module sh_aload_gate (input clk, input load, input si, input [7:0] d,
                      output so);
  wire [7:0] tmp, tmpn, dn, set, rst;
  wire [7:0] sh = {tmp[6:0], si};
  genvar i;
  generate for (i = 0; i < 8; i = i + 1) begin : stage
    not  n  (dn[i], d[i]);
    and  as (set[i], load, d[i]);
    and  ar (rst[i], load, dn[i]);
    dff_sr_gate ff (.clk(clk), .d(sh[i]), .set(set[i]), .rst(rst[i]),
                    .q(tmp[i]), .qn(tmpn[i]));
  end endgenerate
  buf b_so (so, tmp[7]);
endmodule

// ---------------- (2) Data-flow model ----------------
module sh_aload_dataflow (input clk, input load, input si, input [7:0] d,
                          output so);
  wire [7:0] tmp, m;
  assign m   = load ? d : (~clk ? {tmp[6:0], si} : m);
  assign tmp = load ? d : ( clk ? m : tmp);
  assign so  = tmp[7];
endmodule

// ---------------- (3) Behavioral model ----------------
module sh_aload_behav (input clk, input load, input si, input [7:0] d,
                       output so);
  reg [7:0] tmp;
  always @(posedge clk or posedge load)
  begin
    if (load)
      tmp <= d;
    else
      tmp <= {tmp[6:0], si};
  end
  assign so = tmp[7];
endmodule
