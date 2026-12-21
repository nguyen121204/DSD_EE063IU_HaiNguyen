// DSD Lab 3 Homework (Midterm HW) - Exercise B7
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
`timescale 1ns/1ps

// --- Source: B7_cla4.v ---
// B7 - 4-bit carry-lookahead adder (book Section 4.2), two-level carry logic
//      g_i = a_i b_i, p_i = a_i ^ b_i, s_i = p_i ^ c_i
//      c1 = g0 + p0 c0
//      c2 = g1 + p1 g0 + p1 p0 c0
//      c3 = g2 + p2 g1 + p2 p1 g0 + p2 p1 p0 c0
//      c4 = g3 + p3 g2 + p3 p2 g1 + p3 p2 p1 g0 + p3 p2 p1 p0 c0
module cla4_gl (input [3:0] a, b, input c0, output [3:0] s, output c4);
  wire [3:0] g, p;
  wire c1, c2, c3;
  wire t10, t20, t21, t30, t31, t32, t40, t41, t42, t43;
  and ag0 (g[0], a[0], b[0]);  xor xp0 (p[0], a[0], b[0]);
  and ag1 (g[1], a[1], b[1]);  xor xp1 (p[1], a[1], b[1]);
  and ag2 (g[2], a[2], b[2]);  xor xp2 (p[2], a[2], b[2]);
  and ag3 (g[3], a[3], b[3]);  xor xp3 (p[3], a[3], b[3]);
  and a10 (t10, p[0], c0);
  or  o1  (c1, g[0], t10);
  and a21 (t21, p[1], g[0]);
  and a20 (t20, p[1], p[0], c0);
  or  o2  (c2, g[1], t21, t20);
  and a32 (t32, p[2], g[1]);
  and a31 (t31, p[2], p[1], g[0]);
  and a30 (t30, p[2], p[1], p[0], c0);
  or  o3  (c3, g[2], t32, t31, t30);
  and a43 (t43, p[3], g[2]);
  and a42 (t42, p[3], p[2], g[1]);
  and a41 (t41, p[3], p[2], p[1], g[0]);
  and a40 (t40, p[3], p[2], p[1], p[0], c0);
  or  o4  (c4, g[3], t43, t42, t41, t40);
  xor xs0 (s[0], p[0], c0);
  xor xs1 (s[1], p[1], c1);
  xor xs2 (s[2], p[2], c2);
  xor xs3 (s[3], p[3], c3);
endmodule
