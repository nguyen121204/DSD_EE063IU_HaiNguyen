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

// ---------------- (1) Gate-level / structural model (MAX = 10) ------
module cnt_mod_gate (input clk, input clr, output [3:0] q);
  wire [3:0] inc, d, qn;
  wire t2, t3, nine, nine_n;
  not g0 (inc[0], q[0]);
  xor g1 (inc[1], q[1], q[0]);
  and a2 (t2, q[1], q[0]);
  xor g2 (inc[2], q[2], t2);
  and a3 (t3, t2, q[2]);
  xor g3 (inc[3], q[3], t3);
  not n1 (qn[1], q[1]);
  not n2 (qn[2], q[2]);
  and dz (nine, q[3], qn[2], qn[1], q[0]);   // state 9 = 1001
  not nn (nine_n, nine);
  genvar i;
  generate for (i = 0; i < 4; i = i + 1) begin : slice
    and z (d[i], inc[i], nine_n);            // 9 -> 0
    dff_r_gate ff (.clk(clk), .d(d[i]), .rst(clr), .q(q[i]));
  end endgenerate
endmodule

// ---------------- (2) Data-flow model (parameterised) ----------------
module cnt_mod_dataflow #(parameter W = 4, MAX = 10)
                         (input clk, input clr, output [W-1:0] q);
  wire [W-1:0] d, m;
  assign d = (q == MAX-1) ? {W{1'b0}} : q + 1'b1;
  assign m = clr ? {W{1'b0}} : (~clk ? d : m);
  assign q = clr ? {W{1'b0}} : ( clk ? m : q);
endmodule

// ---------------- (3) Behavioral model ----------------
module cnt_mod_behav (clk, clr, q);
  parameter MAX_SQRT = 4, MAX = (MAX_SQRT*MAX_SQRT);
  input                 clk, clr;
  output [MAX_SQRT-1:0] q;
  reg    [MAX_SQRT-1:0] cnt;
  always @ (posedge clk or posedge clr)
  begin
    if (clr)
      cnt <= 0;
    else
      cnt <= (cnt + 1) % MAX;
  end
  assign q = cnt;
endmodule
