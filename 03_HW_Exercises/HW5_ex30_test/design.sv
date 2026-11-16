`timescale 1ns/1ps

// ---------------- (1) Gate-level / structural model (minimised) -----
module dec8_dc_gate (input [2:0] sel, output [7:0] res);
  wire [2:0] n;
  not i0 (n[0], sel[0]);
  not i1 (n[1], sel[1]);
  not i2 (n[2], sel[2]);
  and a0 (res[0], n[2], n[1], n[0]);
  and a1 (res[1], n[2], n[1], sel[0]);
  and a2 (res[2], sel[1], n[0]);       // 010 (+110 don't care)
  and a3 (res[3], sel[1], sel[0]);     // 011 (+111 don't care)
  and a4 (res[4], sel[2], n[0]);       // 100 (+110 don't care)
  and a5 (res[5], sel[2], sel[0]);     // 101 (+111 don't care)
  buf b6 (res[6], 1'b0);
  buf b7 (res[7], 1'b0);
endmodule

// ---------------- (2) Data-flow model ----------------
module dec8_dc_dataflow (input [2:0] sel, output [7:0] res);
  assign res = (sel > 3'd5) ? 8'bxxxxxxxx : (8'b1 << sel);
endmodule

// ---------------- (3) Behavioral model ----------------
module dec8_dc_behav (input [2:0] sel, output reg [7:0] res);
  always @(sel) begin
    case (sel)
      3'b000  : res = 8'b00000001;
      3'b001  : res = 8'b00000010;
      3'b010  : res = 8'b00000100;
      3'b011  : res = 8'b00001000;
      3'b100  : res = 8'b00010000;
      3'b101  : res = 8'b00100000;
      default : res = 8'bxxxxxxxx;
    endcase
  end
endmodule
