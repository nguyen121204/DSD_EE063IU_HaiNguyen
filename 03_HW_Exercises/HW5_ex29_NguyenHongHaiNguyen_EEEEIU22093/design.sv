`timescale 1ns/1ps

// ---------------- (1) Gate-level / structural model ----------------
module dec8_gate (input [2:0] sel, output [7:0] res);
  wire [2:0] n;
  not i0 (n[0], sel[0]);
  not i1 (n[1], sel[1]);
  not i2 (n[2], sel[2]);
  and a0 (res[0], n[2],   n[1],   n[0]);
  and a1 (res[1], n[2],   n[1],   sel[0]);
  and a2 (res[2], n[2],   sel[1], n[0]);
  and a3 (res[3], n[2],   sel[1], sel[0]);
  and a4 (res[4], sel[2], n[1],   n[0]);
  and a5 (res[5], sel[2], n[1],   sel[0]);
  and a6 (res[6], sel[2], sel[1], n[0]);
  and a7 (res[7], sel[2], sel[1], sel[0]);
endmodule

// ---------------- (2) Data-flow model ----------------
module dec8_dataflow (input [2:0] sel, output [7:0] res);
  assign res[0] = ~sel[2] & ~sel[1] & ~sel[0];
  assign res[1] = ~sel[2] & ~sel[1] &  sel[0];
  assign res[2] = ~sel[2] &  sel[1] & ~sel[0];
  assign res[3] = ~sel[2] &  sel[1] &  sel[0];
  assign res[4] =  sel[2] & ~sel[1] & ~sel[0];
  assign res[5] =  sel[2] & ~sel[1] &  sel[0];
  assign res[6] =  sel[2] &  sel[1] & ~sel[0];
  assign res[7] =  sel[2] &  sel[1] &  sel[0];
endmodule

// ---------------- (3) Behavioral model ----------------
module dec8_behav (input [2:0] sel, output reg [7:0] res);
  always @(sel)
  begin
    case (sel)
      3'b000  : res = 8'b00000001;
      3'b001  : res = 8'b00000010;
      3'b010  : res = 8'b00000100;
      3'b011  : res = 8'b00001000;
      3'b100  : res = 8'b00010000;
      3'b101  : res = 8'b00100000;
      3'b110  : res = 8'b01000000;
      default : res = 8'b10000000;
    endcase
  end
endmodule
