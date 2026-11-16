`timescale 1ns/1ps
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
// Problem B4 - One-Digit BCD Adder (Hierarchical: fa_gate -> rca4 -> bcdadd)

module fa_gate (input wire a, b, ci, output wire s, co);
  wire p, g, c1;
  xor g1 (p, a, b);
  xor g2 (s, p, ci);
  and g3 (g, a, b);
  and g4 (c1, p, ci);
  or  g5 (co, g, c1);
endmodule

module rca4 (input wire [3:0] a, b, input wire ci, output wire [3:0] s, output wire co);
  wire [4:0] c;
  assign c[0] = ci;
  genvar i;
  generate
    for (i = 0; i < 4; i = i + 1) begin : gen_fa
      fa_gate u_fa (.a(a[i]), .b(b[i]), .ci(c[i]), .s(s[i]), .co(c[i+1]));
    end
  endgenerate
  assign co = c[4];
endmodule

module bcdadd_str (input wire [3:0] a, b, input wire cin, output wire [3:0] s, output wire cout);
  wire [3:0] z;
  wire k, t1, t2, c, unused_co;
  wire zero_w;

  rca4 add1 (.a(a), .b(b), .ci(cin), .s(z), .co(k));

  // c = k + z3*z2 + z3*z1
  and g_t1 (t1, z[3], z[2]);
  and g_t2 (t2, z[3], z[1]);
  or  g_c  (c, k, t1, t2);
  buf g_co (cout, c);

  // Add {0, c, c, 0} using rca4 with ci = 0
  buf g_z  (zero_w, 1'b0);
  rca4 add2 (.a(z), .b({zero_w, c, c, zero_w}), .ci(zero_w), .s(s), .co(unused_co));
endmodule

module bcdadd_df (input wire [3:0] a, b, input wire cin, output wire [3:0] s, output wire cout);
  wire [4:0] z    = {1'b0, a} + {1'b0, b} + {4'b0, cin};
  wire       c    = (z > 5'd9);
  wire [4:0] corr = c ? (z + 5'd6) : z;
  assign s    = corr[3:0];
  assign cout = c;
endmodule

module bcdadd_beh (input wire [3:0] a, b, input wire cin, output reg [3:0] s, output reg cout);
  reg [4:0] z;
  always @(*) begin
    z = {1'b0, a} + {1'b0, b} + {4'b0, cin};
    if (z > 5'd9) begin
      z    = z + 5'd6;
      cout = 1'b1;
    end else begin
      cout = 1'b0;
    end
    s = z[3:0];
  end
endmodule
