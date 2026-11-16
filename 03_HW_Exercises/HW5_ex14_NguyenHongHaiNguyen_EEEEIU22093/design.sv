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
module cnt_updn_gate (input clk, input clr, input up_down, output [3:0] q);
  wire [2:0] a;
  wire [3:0] d;
  wire t2, t3;
  xnor x0 (a[0], q[0], up_down);       // A = Q (up) or Q' (down)
  xnor x1 (a[1], q[1], up_down);
  xnor x2 (a[2], q[2], up_down);
  not  g0 (d[0], q[0]);                // T0 = 1
  xor  g1 (d[1], q[1], a[0]);          // T1 = A0
  and  c2 (t2, a[0], a[1]);
  xor  g2 (d[2], q[2], t2);            // T2 = A0 & A1
  and  c3 (t3, t2, a[2]);
  xor  g3 (d[3], q[3], t3);            // T3 = A0 & A1 & A2
  dff_r_gate f0 (.clk(clk), .d(d[0]), .rst(clr), .q(q[0]));
  dff_r_gate f1 (.clk(clk), .d(d[1]), .rst(clr), .q(q[1]));
  dff_r_gate f2 (.clk(clk), .d(d[2]), .rst(clr), .q(q[2]));
  dff_r_gate f3 (.clk(clk), .d(d[3]), .rst(clr), .q(q[3]));
endmodule

// ---------------- (2) Data-flow model ----------------
module cnt_updn_dataflow (input clk, input clr, input up_down, output [3:0] q);
  wire [3:0] d, m;
  assign d = up_down ? q + 4'd1 : q - 4'd1;
  assign m = clr ? 4'b0000 : (~clk ? d : m);
  assign q = clr ? 4'b0000 : ( clk ? m : q);
endmodule

// ---------------- (3) Behavioral model ----------------
module cnt_updn_behav (input clk, input clr, input up_down, output [3:0] q);
  reg [3:0] tmp;
  always @(posedge clk or posedge clr)
  begin
    if (clr)
      tmp <= 4'b0000;
    else if (up_down)
      tmp <= tmp + 1'b1;
    else
      tmp <= tmp - 1'b1;
  end
  assign q = tmp;
endmodule
