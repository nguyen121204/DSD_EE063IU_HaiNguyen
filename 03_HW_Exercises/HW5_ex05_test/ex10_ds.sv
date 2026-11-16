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

// ---------------- (1) Gate-level / structural model ----------------
module cnt_dn_sset_gate (input clk, input s, output [3:0] q);
  wire [3:0] dec, d;
  wire b2, b3;
  not  n0 (dec[0], q[0]);              // Q0 always toggles
  xnor x1 (dec[1], q[1], q[0]);        // Q1 toggles when Q0 = 0
  nor  r2 (b2, q[1], q[0]);
  xor  x2 (dec[2], q[2], b2);
  nor  r3 (b3, q[2], q[1], q[0]);
  xor  x3 (dec[3], q[3], b3);
  or   o0 (d[0], s, dec[0]);           // synchronous set: force D = 1
  or   o1 (d[1], s, dec[1]);
  or   o2 (d[2], s, dec[2]);
  or   o3 (d[3], s, dec[3]);
  reg_gate #(4) r (.clk(clk), .d(d), .q(q));
endmodule

// ---------------- (2) Data-flow model ----------------
module cnt_dn_sset_dataflow (input clk, input s, output [3:0] q);
  wire [3:0] d, m;
  assign d = s ? 4'b1111 : q - 4'd1;   // next-state expression
  assign m = ~clk ? d : m;             // master latch
  assign q =  clk ? m : q;             // slave latch
endmodule

// ---------------- (3) Behavioral model ----------------
module cnt_dn_sset_behav (input clk, input s, output [3:0] q);
  reg [3:0] tmp;
  always @(posedge clk)
  begin
    if (s)
      tmp <= 4'b1111;
    else
      tmp <= tmp - 1'b1;
  end
  assign q = tmp;
endmodule
