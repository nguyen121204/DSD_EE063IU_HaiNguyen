`timescale 1ns/1ps

// 2-to-1 MUX gate level
module mux2_gate (input a, input b, input s, output y);
  wire sn, t0, t1;
  not (sn, s);
  and (t0, a, sn);
  and (t1, b, s);
  or  (y, t0, t1);
endmodule

// D-Latch with gate
module dlatch_sr_gate (input g, input d, input set, input rst, output q, output qn);
  wire dn, set_n, rst_n, s_g, r_g;
  not (dn, d);
  not (set_n, set);
  not (rst_n, rst);
  nand #1 (s_g, d, g);
  nand #1 (r_g, dn, g);
  nand #1 (q,  s_g, qn, rst_n);
  nand #1 (qn, r_g, q,  set_n);
endmodule

// ---------------- (1) Gate-level / structural model ----------------
module mux3_latch_gate (
  input  a, input b, input c, input d,
  input  [1:0] s,
  output o
);
  wire m01, mx, en, qn;
  mux2_gate u0 (.a(a),   .b(b), .s(s[0]), .y(m01));  // s1 = 0: a or b
  mux2_gate u1 (.a(m01), .b(c), .s(s[1]), .y(mx));   // s1 = 1: c
  nand      ge (en, s[1], s[0]);                     // G = ~(s1 & s0)
  dlatch_sr_gate L (.g(en), .d(mx), .set(1'b0), .rst(1'b0), .q(o), .qn(qn));
endmodule

// ---------------- (2) Data-flow model ----------------
module mux3_latch_dataflow (
  input  a, input b, input c, input d,
  input  [1:0] s,
  output o
);
  assign o = (s == 2'b00) ? a :
             (s == 2'b01) ? b :
             (s == 2'b10) ? c : o;           // s = 11: keep value (latch)
endmodule

// ---------------- (3) Behavioral model ----------------
module mux3_latch_behav (
  input  a, input b, input c, input d,
  input  [1:0] s,
  output reg o
);
  always @(a or b or c or d or s)
  begin
    if (s == 2'b00)
      o = a;
    else if (s == 2'b01)
      o = b;
    else if (s == 2'b10)
      o = c;
  end
endmodule
