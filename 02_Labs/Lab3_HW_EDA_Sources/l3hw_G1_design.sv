// DSD Lab 3 Homework (Midterm HW) - Exercise G1
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
`timescale 1ns/1ps

// --- Source: G1_lab1_fixed.v ---
// G1 - corrected Lab 1 code (answer key)
// Bugs 1-3: the port list must use the same names as the declarations (Verilog is case sensitive: a != A,
//           Cum is a typo for Sum); the carry OR gate must combine z = AB and y = (A^B)Cin, not x and y.
module full_adder_STRU (A, B, Cin, Sum, Carry);
  output Sum, Carry;
  input  A, B, Cin;
  wire   x, y, z;
  xor g1 (x, A, B);
  xor g2 (Sum, x, Cin);
  and g3 (y, x, Cin);
  and g4 (z, A, B);
  or  g5 (Carry, z, y);
endmodule

// Bugs 4-6: the keyword module and endmodule are missing; case (A | B | Cin) is a 1-bit OR, so only rows
//           3'b000 and 3'b001 can ever match - the three inputs must be CONCATENATED: case ({A, B, Cin}).
module full_adder_BH1 (input wire A, B, Cin, output reg S, output reg Cout);
  always @(A or B or Cin)
    case ({A, B, Cin})
      3'b000: begin S = 0; Cout = 0; end
      3'b001: begin S = 1; Cout = 0; end
      3'b010: begin S = 1; Cout = 0; end
      3'b011: begin S = 0; Cout = 1; end
      3'b100: begin S = 1; Cout = 0; end
      3'b101: begin S = 0; Cout = 1; end
      3'b110: begin S = 0; Cout = 1; end
      3'b111: begin S = 1; Cout = 1; end
    endcase
endmodule

// Bug 7: s[1] is the MSB of the select: s = 2'b01 (s[0] = 1, s[1] = 0) must select in[1], not in[2].
// Style: combinational always blocks use blocking assignments (=).
module mux41beh_v1 (in, s, y);
  output y;
  input [3:0] in;
  input [1:0] s;
  reg y;
  always @(in, s)
    if      (s[1] == 0 && s[0] == 0) y = in[0];
    else if (s[1] == 0 && s[0] == 1) y = in[1];
    else if (s[1] == 1 && s[0] == 0) y = in[2];
    else                             y = in[3];
endmodule

// Bug 8 (style, not accepted by every tool): assign inside always is a procedural continuous assignment;
//        a combinational always block uses ordinary blocking assignments.
module allgate_BH (a, b, yand, yor, ynot, ynand, ynor, yxor, yxnor);
  input a, b;
  output yand, yor, ynot, ynand, ynor, yxor, yxnor;
  reg yand, yor, ynot, ynand, ynor, yxor, yxnor;
  always @(*) begin
    yand = a & b;  yor = a | b;  ynot = ~a;  ynand = ~(a & b);
    ynor = ~(a | b);  yxor = a ^ b;  yxnor = ~(a ^ b);
  end
endmodule

// Bug 9: allgate_BH has 9 ports but only 8 were connected - yxnor was lost and every LED showed a
//        different gate than intended. Connect by NAME so the mistake cannot happen.
module lab1_ex1 (SW, LEDG, LEDR);
  input  [17:0] SW;
  output [7:0]  LEDG;
  output [17:0] LEDR;
  assign LEDR = SW;
  assign LEDG[7] = 1'b0;
  allgate_BH DUT (.a(SW[1]), .b(SW[2]), .yand(LEDG[6]), .yor(LEDG[5]), .ynot(LEDG[4]), .ynand(LEDG[3]),
                  .ynor(LEDG[2]), .yxor(LEDG[1]), .yxnor(LEDG[0]));
endmodule
