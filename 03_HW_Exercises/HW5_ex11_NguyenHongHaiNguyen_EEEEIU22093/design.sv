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

// ---------------- (1) Gate-level / structural model ----------------
module cnt_aload_gate (input clk, input load, input [3:0] d, output [3:0] q);
  wire [3:0] inc, set, rst, dn, qn;
  wire t2, t3;
  not g0 (inc[0], q[0]);
  xor g1 (inc[1], q[1], q[0]);
  and a2 (t2, q[1], q[0]);
  xor g2 (inc[2], q[2], t2);
  and a3 (t3, t2, q[2]);
  xor g3 (inc[3], q[3], t3);
  genvar i;
  generate for (i = 0; i < 4; i = i + 1) begin : slice
    not n  (dn[i], d[i]);
    and as (set[i], load, d[i]);
    and ar (rst[i], load, dn[i]);
    dff_sr_gate ff (.clk(clk), .d(inc[i]), .set(set[i]), .rst(rst[i]),
                    .q(q[i]), .qn(qn[i]));
  end endgenerate
endmodule

// ---------------- (2) Data-flow model ----------------
module cnt_aload_dataflow (input clk, input load, input [3:0] d, output [3:0] q);
  wire [3:0] inc, m;
  assign inc = q + 4'd1;
  assign m = load ? d : (~clk ? inc : m);
  assign q = load ? d : ( clk ? m   : q);
endmodule

// ---------------- (3) Behavioral model ----------------
module cnt_aload_behav (input clk, input load, input [3:0] d, output [3:0] q);
  reg [3:0] tmp;
  always @(posedge clk or posedge load)
  begin
    if (load)
      tmp <= d;
    else
      tmp <= tmp + 1'b1;
  end
  assign q = tmp;
endmodule
