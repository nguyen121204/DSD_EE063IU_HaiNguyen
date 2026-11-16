`timescale 1ns/1ps

// 2-to-1 MUX gate level
module mux2_gate (input a, input b, input s, output y);
  wire sn, t0, t1;
  not (sn, s);
  and (t0, a, sn);
  and (t1, b, s);
  or  (y, t0, t1);
endmodule

// ---------------- (1) Gate-level / structural model ----------------
module mux4_case_gate (
  input  a, input b, input c, input d,
  input  [1:0] s,
  output o
);
  wire lo, hi;
  mux2_gate m0 (.a(a),  .b(b),  .s(s[0]), .y(lo));   // s0 selects in pair
  mux2_gate m1 (.a(c),  .b(d),  .s(s[0]), .y(hi));
  mux2_gate m2 (.a(lo), .b(hi), .s(s[1]), .y(o));    // s1 selects pair
endmodule

// ---------------- (2) Data-flow model ----------------
module mux4_case_dataflow (
  input  a, input b, input c, input d,
  input  [1:0] s,
  output o
);
  assign o = s[1] ? (s[0] ? d : c) : (s[0] ? b : a);
endmodule

// ---------------- (3) Behavioral model ----------------
module mux4_case_behav (
  input  a, input b, input c, input d,
  input  [1:0] s,
  output reg o
);
  always @(a or b or c or d or s)
  begin
    case (s)
      2'b00   : o = a;
      2'b01   : o = b;
      2'b10   : o = c;
      default : o = d;
    endcase
  end
endmodule
