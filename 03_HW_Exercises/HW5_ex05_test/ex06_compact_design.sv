`timescale 1ns/1ps

module dlatch_sr_gate (input g, input d, input set, input rst,
                       output q, output qn);
  wire dn, s_n, r_n, pre_n, clr_n;
  not  #1 (dn, d);
  not  #1 (pre_n, set);
  not  #1 (clr_n, rst);
  nand #1 (s_n, d,  g, clr_n);       // set request (blocked by clear)
  nand #1 (r_n, dn, g, pre_n);       // reset request (blocked by preset)
  nand #1 (q,  s_n, qn, pre_n);
  nand #1 (qn, r_n, q,  clr_n);
endmodule

module latch4_ng_pre_gate (input g, input [3:0] d, input pre, output [3:0] q);
  wire       g_n;
  wire [3:0] qn;
  not g_inv (g_n, g);                  // active-low gate -> active-high enable
  genvar i;
  generate for (i = 0; i < 4; i = i + 1) begin : slice
    dlatch_sr_gate u_l (.g(g_n), .d(d[i]), .set(pre), .rst(1'b0),
                        .q(q[i]), .qn(qn[i]));
  end endgenerate
endmodule

module latch4_ng_pre_dataflow (input g, input [3:0] d, input pre,
                               output [3:0] q);
  assign q = pre ? 4'b1111 : (~g ? d : q);
endmodule

module latch4_ng_pre_behav (input g, input [3:0] d, input pre,
                            output reg [3:0] q);
  always @(g or d or pre)
  begin
    if (pre)
      q <= 4'b1111;
    else if (~g)
      q <= d;
  end
endmodule
