// DSD Lab 3 Homework (Midterm HW) - Exercise D3
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
`timescale 1ns/1ps

// --- Source: D1_sr_latch.v ---
// D1 - SR latches built from cross-coupled gates (book Figure 2.27). Every gate has a 1 ns delay (#1)
//      (a) NOR latch, active-high s and r      (b) NAND latch, active-low sn and rn
//      s = r = 1 (NOR) or sn = rn = 0 (NAND) is the forbidden input: q = qn
module sr_latch_nor (input s, r, output q, qn);
  nor #1 g1 (q,  r, qn);
  nor #1 g2 (qn, s, q);
endmodule

module sr_latch_nand (input sn, rn, output q, qn);
  nand #1 g1 (q,  sn, qn);
  nand #1 g2 (qn, rn, q);
endmodule

// --- Source: D2_gated_latch.v ---
// D2 - Gated (clocked) SR latch and gated D latch (level sensitive: transparent while en = 1)
//      uses sr_latch_nand (D1)
module gated_sr_latch (input s, r, en, output q, qn);
  wire sn, rn;
  nand #1 g1 (sn, s, en);
  nand #1 g2 (rn, r, en);
  sr_latch_nand l (.sn(sn), .rn(rn), .q(q), .qn(qn));
endmodule

module d_latch_gl (input d, en, output q, qn);
  wire dn, sn, rn;
  not  #1 g0 (dn, d);
  nand #1 g1 (sn, d, en);
  nand #1 g2 (rn, dn, en);
  sr_latch_nand l (.sn(sn), .rn(rn), .q(q), .qn(qn));
endmodule

// --- Source: D3_dff_ms.v ---
// D3 - Positive-edge-triggered master-slave D flip-flop made of two D latches (uses d_latch_gl, D2)
//      master is transparent while clk = 0, slave while clk = 1  ->  q takes d at the rising edge
module dff_ms_gl (input d, clk, output q, qn);
  wire clkn, qm, qmn;
  not #1 g0 (clkn, clk);
  d_latch_gl master (.d(d),  .en(clkn), .q(qm), .qn(qmn));
  d_latch_gl slave  (.d(qm), .en(clk),  .q(q),  .qn(qn));
endmodule
