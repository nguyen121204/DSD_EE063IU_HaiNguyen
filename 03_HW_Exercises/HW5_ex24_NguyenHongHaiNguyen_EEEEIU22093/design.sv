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

module dff_gate (input clk, input d, output q);
  wire qn;
  dff_sr_gate u (.clk(clk), .d(d), .set(1'b0), .rst(1'b0), .q(q), .qn(qn));
endmodule

module mux2_gate (input a, input b, input s, output y);
  wire sn, t0, t1;
  not (sn, s);
  and (t0, a, sn);
  and (t1, b, s);
  or  (y, t0, t1);
endmodule

// ---------------- (1) Gate-level model ----------------
module sh_sload_gate (input clk, input sload, input si, input [7:0] d,
                      output so);
  wire [7:0] tmp, dn;
  wire [7:0] sh = {tmp[6:0], si};
  genvar i;
  generate for (i = 0; i < 8; i = i + 1) begin : stage
    mux2_gate m  (.a(sh[i]), .b(d[i]), .s(sload), .y(dn[i]));
    dff_gate  ff (.clk(clk), .d(dn[i]), .q(tmp[i]));
  end endgenerate
  buf b_so (so, tmp[7]);
endmodule

// ---------------- (2) Data-flow model ----------------
module sh_sload_dataflow (input clk, input sload, input si, input [7:0] d,
                          output so);
  wire [7:0] tmp, dn, m;
  assign dn  = sload ? d : {tmp[6:0], si};
  assign m   = ~clk ? dn : m;
  assign tmp =  clk ? m : tmp;
  assign so  = tmp[7];
endmodule

// ---------------- (3) Behavioral model ----------------
module sh_sload_behav (input clk, input sload, input si, input [7:0] d,
                       output so);
  reg [7:0] tmp;
  always @(posedge clk)
  begin
    if (sload)
      tmp <= d;
    else
      tmp <= {tmp[6:0], si};
  end
  assign so = tmp[7];
endmodule
