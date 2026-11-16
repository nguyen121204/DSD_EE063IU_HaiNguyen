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

// ---------------- (1) Gate-level / structural model ----------------
module cnt_aclr_ce_gate (input clk, input clr, input ce, output [3:0] q);
  wire [3:0] t, d;
  buf b0 (t[0], ce);                   // T0 = ce
  and a1 (t[1], t[0], q[0]);           // T1 = ce & Q0
  and a2 (t[2], t[1], q[1]);           // T2 = ce & Q0 & Q1
  and a3 (t[3], t[2], q[2]);           // T3 = ce & Q0 & Q1 & Q2
  genvar i;
  generate for (i = 0; i < 4; i = i + 1) begin : slice
    xor x (d[i], q[i], t[i]);          // Di = Qi ^ Ti
    dff_r_gate ff (.clk(clk), .d(d[i]), .rst(clr), .q(q[i]));
  end endgenerate
endmodule

// ---------------- (2) Data-flow model ----------------
module cnt_aclr_ce_dataflow (input clk, input clr, input ce, output [3:0] q);
  wire [3:0] t, d, m;
  assign t = {ce & q[2] & q[1] & q[0], ce & q[1] & q[0], ce & q[0], ce};
  assign d = q ^ t;
  assign m = clr ? 4'b0000 : (~clk ? d : m);
  assign q = clr ? 4'b0000 : ( clk ? m : q);
endmodule

// ---------------- (3) Behavioral model ----------------
module cnt_aclr_ce_behav (input clk, input clr, input ce, output [3:0] q);
  reg [3:0] tmp;
  always @(posedge clk or posedge clr)
  begin
    if (clr)
      tmp <= 4'b0000;
    else if (ce)
      tmp <= tmp + 1'b1;
  end
  assign q = tmp;
endmodule
