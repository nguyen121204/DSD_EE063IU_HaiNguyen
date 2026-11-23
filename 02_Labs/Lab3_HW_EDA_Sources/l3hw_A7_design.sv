// DSD Lab 3 Homework (Midterm HW) - Exercise A7
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
`timescale 1ns/1ps

// --- Source: A7_parity.v ---
// A7 - Even parity generator (4 data bits) and parity checker (4 data bits + parity bit)
//      p = d3 ^ d2 ^ d1 ^ d0  makes the number of 1s in {d, p} even.
//      err = d3 ^ d2 ^ d1 ^ d0 ^ p  is 1 when a single bit was flipped.
module parity_gen4 (input [3:0] d, output p);
  wire x01, x23;
  xor g1 (x01, d[0], d[1]);
  xor g2 (x23, d[2], d[3]);
  xor g3 (p, x01, x23);
endmodule

module parity_chk4 (input [3:0] d, input p, output err);
  wire pg;
  parity_gen4 u1 (.d(d), .p(pg));
  xor g4 (err, pg, p);
endmodule

module parity_top (input [3:0] d, input p_in, output p_gen, err);
  parity_gen4 ug (.d(d), .p(p_gen));
  parity_chk4 uc (.d(d), .p(p_in), .err(err));
endmodule
