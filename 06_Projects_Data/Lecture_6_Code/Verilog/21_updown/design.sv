`timescale 1ns/1ps
// 4-bit synchronous up/down counter
// rst = 1: q = 0 (async) | en = 0: hold | up = 1: count up | up = 0: count down
module tff(input t, clk, rst, output reg q);       // leaf cell: T flip-flop
  always @(posedge clk or posedge rst)
    if (rst) q <= 1'b0; else if (t) q <= ~q;
endmodule

// Structural: 4 T flip-flops + toggle logic (Ti = en.(up.Q(i-1)...Q0 + up'.Q'(i-1)...Q'0))
module updown_str(input clk, rst, en, up, output [3:0] q);
  wire up_n, u1, u2, u3, d1, d2, d3, a1, a2, a3, b1, b2, b3, t1, t2, t3;
  wire [3:0] qn;
  not  n0(up_n, up);
  not  n1(qn[0], q[0]), n2(qn[1], q[1]), n3(qn[2], q[2]);
  buf  b0(u1, q[0]);         and g1(u2, u1, q[1]);  and g2(u3, u2, q[2]);   // count-up terms
  buf  b4(d1, qn[0]);        and g3(d2, d1, qn[1]); and g4(d3, d2, qn[2]);  // count-down terms
  and  g5(a1, up, u1), g6(a2, up, u2), g7(a3, up, u3);
  and  g8(b1, up_n, d1), g9(b2, up_n, d2), g10(b3, up_n, d3);
  or   o1(t1, a1, b1), o2(t2, a2, b2), o3(t3, a3, b3);
  wire e1, e2, e3;
  and  e_1(e1, en, t1), e_2(e2, en, t2), e_3(e3, en, t3);
  tff  f0(en, clk, rst, q[0]);
  tff  f1(e1, clk, rst, q[1]);
  tff  f2(e2, clk, rst, q[2]);
  tff  f3(e3, clk, rst, q[3]);
endmodule

// Dataflow: next-state written with assign; one register stores the state
module updown_df(input clk, rst, en, up, output reg [3:0] q);
  wire [3:0] q_next;
  assign q_next = !en ? q : (up ? q + 4'd1 : q - 4'd1);
  always @(posedge clk or posedge rst)
    if (rst) q <= 4'd0; else q <= q_next;
endmodule

// Behavioral
module updown_beh(input clk, rst, en, up, output reg [3:0] q);
  always @(posedge clk or posedge rst) begin
    if (rst)     q <= 4'd0;
    else if (en) begin
      if (up)    q <= q + 1;
      else       q <= q - 1;
    end
  end
endmodule
