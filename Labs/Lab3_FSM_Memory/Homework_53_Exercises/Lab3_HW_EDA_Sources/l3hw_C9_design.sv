// DSD Lab 3 Homework (Midterm HW) - Exercise C9
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
`timescale 1ns/1ps

// --- Source: C9_seg7.v ---
// C9 - BCD to 7-segment decoder for the DE2-115 HEX displays (segments are ACTIVE LOW: 0 = on)
//      inputs A B C D (A = MSB), valid codes 0 - 9 (10 - 15 are don't-cares)
//      active-high minimized equations (book Example 3.10 derives segment a):
//      a = A + C + BD + B'D'        b = B' + C'D' + CD          c = B + C' + D
//      d = A + B'D' + B'C + CD' + BC'D                          e = B'D' + CD'
//      f = A + C'D' + BC' + BD'     g = A + B'C + BC' + CD'
//      hex[0] = segment a ... hex[6] = segment g ; hex[i] = NOT(segment)
module seg7_gl (input [3:0] bcd, output [6:0] hex);
  wire A = bcd[3], B = bcd[2], C = bcd[1], D = bcd[0];
  wire An, Bn, Cn, Dn;
  wire sa, sb, sc, sd, se, sf, sg;
  wire a1, a2, b1, b2, d1, d2, d3, d4, e1, e2, f1, f2, f3, g1, g2, g3;
  not n1 (An, A);  not n2 (Bn, B);  not n3 (Cn, C);  not n4 (Dn, D);
  and ta1 (a1, B, D);        and ta2 (a2, Bn, Dn);
  or  sa_ (sa, A, C, a1, a2);
  and tb1 (b1, Cn, Dn);      and tb2 (b2, C, D);
  or  sb_ (sb, Bn, b1, b2);
  or  sc_ (sc, B, Cn, D);
  and td1 (d1, Bn, Dn);      and td2 (d2, Bn, C);     and td3 (d3, C, Dn);   and td4 (d4, B, Cn, D);
  or  sd_ (sd, A, d1, d2, d3, d4);
  and te1 (e1, Bn, Dn);      and te2 (e2, C, Dn);
  or  se_ (se, e1, e2);
  and tf1 (f1, Cn, Dn);      and tf2 (f2, B, Cn);     and tf3 (f3, B, Dn);
  or  sf_ (sf, A, f1, f2, f3);
  and tg1 (g1, Bn, C);       and tg2 (g2, B, Cn);     and tg3 (g3, C, Dn);
  or  sg_ (sg, A, g1, g2, g3);
  not h0 (hex[0], sa);  not h1 (hex[1], sb);  not h2 (hex[2], sc);  not h3 (hex[3], sd);
  not h4 (hex[4], se);  not h5 (hex[5], sf);  not h6 (hex[6], sg);
endmodule
