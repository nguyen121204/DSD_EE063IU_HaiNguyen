`timescale 1ns/1ps

// ---------------- (1) Gate-level / structural model ----------------
module mux4_if_gate (
  input  a, input b, input c, input d,
  input  [1:0] s,
  output o
);
  wire s0n, s1n, t0, t1, t2, t3;
  not  n0 (s0n, s[0]);
  not  n1 (s1n, s[1]);
  and  g0 (t0, s1n, s0n, a);           // s = 00 -> a
  and  g1 (t1, s1n, s[0], b);          // s = 01 -> b
  and  g2 (t2, s[1], s0n, c);          // s = 10 -> c
  and  g3 (t3, s[1], s[0], d);         // s = 11 -> d
  or   g4 (o, t0, t1, t2, t3);
endmodule

// ---------------- (2) Data-flow model ----------------
module mux4_if_dataflow (
  input  a, input b, input c, input d,
  input  [1:0] s,
  output o
);
  assign o = (~s[1] & ~s[0] & a) | (~s[1] & s[0] & b) |
             ( s[1] & ~s[0] & c) | ( s[1] & s[0] & d);
endmodule

// ---------------- (3) Behavioral model ----------------
module mux4_if_behav (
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
    else
      o = d;
  end
endmodule
