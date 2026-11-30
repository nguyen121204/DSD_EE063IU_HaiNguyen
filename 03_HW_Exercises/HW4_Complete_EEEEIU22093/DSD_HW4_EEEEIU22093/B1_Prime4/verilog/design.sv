`timescale 1ns/1ps
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
// Problem B1 - 4-bit Prime-Number Detector (2, 3, 5, 7, 11, 13)
// Minimal SOP: p = n3'n2'n1 + n3'n1n0 + n2n1'n0 + n2'n1n0

module prime4_str (input wire [3:0] n, output wire p);
  wire n3_n, n2_n, n1_n;
  wire t0, t1, t2, t3;

  not g_inv3 (n3_n, n[3]);
  not g_inv2 (n2_n, n[2]);
  not g_inv1 (n1_n, n[1]);

  and g_a0 (t0, n3_n, n2_n, n[1]);
  and g_a1 (t1, n3_n, n[1], n[0]);
  and g_a2 (t2, n[2], n1_n, n[0]);
  and g_a3 (t3, n2_n, n[1], n[0]);

  or  g_or (p, t0, t1, t2, t3);
endmodule

module prime4_df (input wire [3:0] n, output wire p);
  assign p = (~n[3] & ~n[2] &  n[1])
           | (~n[3] &  n[1] &  n[0])
           | ( n[2] & ~n[1] &  n[0])
           | (~n[2] &  n[1] &  n[0]);
endmodule

module prime4_beh (input wire [3:0] n, output reg p);
  always @(*) begin
    case (n)
      4'd2, 4'd3, 4'd5, 4'd7, 4'd11, 4'd13: p = 1'b1;
      default: p = 1'b0;
    endcase
  end
endmodule
