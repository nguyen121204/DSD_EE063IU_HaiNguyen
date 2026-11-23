// DSD Lab 3 Homework (Midterm HW) - Exercise C5
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
`timescale 1ns/1ps

// --- Source: C5_demux4.v ---
// C5 - 1:4 demultiplexer: the input d is routed to output y[s]; the other outputs are 0
module demux4_gl (input d, input [1:0] s, output [3:0] y);
  wire s0n, s1n;
  not n0 (s0n, s[0]);
  not n1 (s1n, s[1]);
  and a0 (y[0], d, s1n,  s0n);
  and a1 (y[1], d, s1n,  s[0]);
  and a2 (y[2], d, s[1], s0n);
  and a3 (y[3], d, s[1], s[0]);
endmodule
