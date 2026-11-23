`timescale 1ns/1ps
// D flip-flop: q takes the value of d at the rising edge of clk
// rst = 1 clears q to 0 immediately (asynchronous reset)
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

// Dataflow: two latches written as conditional continuous assignments
module dff_df(input d, clk, rst, output q, qn);
  wire qm;
  assign qm = rst ? 1'b0 : (clk ? qm : d);    // master latch
  assign q  = rst ? 1'b0 : (clk ? qm : q);    // slave latch
  assign qn = ~q;
endmodule

// Behavioral: edge-triggered always block
module dff_beh(input d, clk, rst, output reg q, output qn);
  always @(posedge clk or posedge rst) begin
    if (rst) q <= 1'b0;
    else     q <= d;
  end
  assign qn = ~q;
endmodule
