`timescale 1ns/1ps
// Basic logic gates: y = a AND b, a OR b, NOT a, NAND, NOR, XOR, XNOR
// ---------- Structural model: gate primitives ----------
module gates_str(input a, b,
                 output y_and, y_or, y_not, y_nand, y_nor, y_xor, y_xnor);
  and  g1(y_and,  a, b);
  or   g2(y_or,   a, b);
  not  g3(y_not,  a);
  nand g4(y_nand, a, b);
  nor  g5(y_nor,  a, b);
  xor  g6(y_xor,  a, b);
  xnor g7(y_xnor, a, b);
endmodule

// ---------- Dataflow model: continuous assignments ----------
module gates_df(input a, b,
                output y_and, y_or, y_not, y_nand, y_nor, y_xor, y_xnor);
  assign y_and  =   a & b;
  assign y_or   =   a | b;
  assign y_not  =  ~a;
  assign y_nand = ~(a & b);
  assign y_nor  = ~(a | b);
  assign y_xor  =   a ^ b;
  assign y_xnor = ~(a ^ b);
endmodule

// ---------- Behavioral model: always block ----------
module gates_beh(input a, b,
                 output reg y_and, y_or, y_not, y_nand, y_nor, y_xor, y_xnor);
  always @(*) begin
    y_and  =   a & b;
    y_or   =   a | b;
    y_not  =  ~a;
    y_nand = ~(a & b);
    y_nor  = ~(a | b);
    y_xor  =   a ^ b;
    y_xnor = ~(a ^ b);
  end
endmodule
