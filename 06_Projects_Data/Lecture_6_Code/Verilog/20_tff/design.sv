`timescale 1ns/1ps
// T flip-flop: t = 0 hold, t = 1 toggle   (rising edge)
// Characteristic equation: Q(next) = T xor Q
// Gated D latch from NAND gates: transparent when en = 1
module dlatch_nand(input d, en, output q, qn);
  wire d_n, s_n, r_n;
  not  g1(d_n, d);
  nand g2(s_n, d,   en);
  nand g3(r_n, d_n, en);
  nand g4(q,  s_n, qn);
  nand g5(qn, r_n, q);
endmodule

// Positive-edge D flip-flop = master latch + slave latch (async reset)
module dff_str(input d, clk, rst, output q, qn);
  wire clk_n, rst_n, dm, em, ds, es, qm, qm_n;
  not g1(clk_n, clk);
  not g2(rst_n, rst);
  and g3(dm, d, rst_n);              // reset forces data = 0
  or  g4(em, clk_n, rst);            // master open while clk = 0
  and g5(ds, qm, rst_n);
  or  g6(es, clk, rst);              // slave open while clk = 1
  dlatch_nand master(dm, em, qm, qm_n);
  dlatch_nand slave (ds, es, q,  qn);
endmodule

// Structural: D flip-flop + XOR gate (D = T xor Q)
module tff_str(input t, clk, rst, output q, qn);
  wire d;
  xor g1(d, t, q);
  dff_str ff(d, clk, rst, q, qn);
endmodule

// Dataflow
module tff_df(input t, clk, rst, output q, qn);
  wire qm;
  assign qm = rst ? 1'b0 : (clk ? qm : (t ^ q));
  assign q  = rst ? 1'b0 : (clk ? qm : q);
  assign qn = ~q;
endmodule

// Behavioral
module tff_beh(input t, clk, rst, output reg q, output qn);
  always @(posedge clk or posedge rst) begin
    if (rst)    q <= 1'b0;
    else if (t) q <= ~q;
  end
  assign qn = ~q;
endmodule
