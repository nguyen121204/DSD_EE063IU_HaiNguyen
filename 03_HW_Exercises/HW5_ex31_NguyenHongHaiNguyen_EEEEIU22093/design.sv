`timescale 1ns/1ps

// ---------------- (1) Gate-level / structural model ----------------
module prio_enc_gate (input [7:0] sel, output [2:0] code);
  wire [7:0] n;
  wire t1_0, t1_1, t2_0, t2_1, t2_2, t2_3;
  not (n[0], sel[0]); not (n[1], sel[1]); not (n[2], sel[2]); not (n[3], sel[3]);
  not (n[4], sel[4]); not (n[5], sel[5]); not (n[6], sel[6]); not (n[7], sel[7]);

  // bit 0: sel[1]&~sel[0] | sel[3]&~sel[2]&~sel[1]&~sel[0] | ...
  wire b0_1, b0_3, b0_5, b0_7;
  and (b0_1, sel[1], n[0]);
  and (b0_3, sel[3], n[2], n[1], n[0]);
  and (b0_5, sel[5], n[4], n[3], n[2], n[1], n[0]);
  and (b0_7, sel[7], n[6], n[5], n[4], n[3], n[2], n[1], n[0]);
  or  (code[0], b0_1, b0_3, b0_5, b0_7);

  // bit 1: active at 2,3,6,7
  wire b1_2, b1_3, b1_6, b1_7;
  and (b1_2, sel[2], n[1], n[0]);
  and (b1_3, sel[3], n[1], n[0]);
  and (b1_6, sel[6], n[5], n[4], n[3], n[2], n[1], n[0]);
  and (b1_7, sel[7], n[5], n[4], n[3], n[2], n[1], n[0]);
  or  (code[1], b1_2, b1_3, b1_6, b1_7);

  // bit 2: active at 4,5,6,7
  wire b2_4, b2_5, b2_6, b2_7;
  and (b2_4, sel[4], n[3], n[2], n[1], n[0]);
  and (b2_5, sel[5], n[3], n[2], n[1], n[0]);
  and (b2_6, sel[6], n[3], n[2], n[1], n[0]);
  and (b2_7, sel[7], n[3], n[2], n[1], n[0]);
  or  (code[2], b2_4, b2_5, b2_6, b2_7);
endmodule

// ---------------- (2) Data-flow model ----------------
module prio_enc_dataflow (input [7:0] sel, output [2:0] code);
  assign code = sel[0] ? 3'b000 :
                sel[1] ? 3'b001 :
                sel[2] ? 3'b010 :
                sel[3] ? 3'b011 :
                sel[4] ? 3'b100 :
                sel[5] ? 3'b101 :
                sel[6] ? 3'b110 :
                sel[7] ? 3'b111 : 3'bxxx;
endmodule

// ---------------- (3) Behavioral model ----------------
module prio_enc_behav (input [7:0] sel, output reg [2:0] code);
  always @(sel)
  begin
    if (sel[0])
      code = 3'b000;
    else if (sel[1])
      code = 3'b001;
    else if (sel[2])
      code = 3'b010;
    else if (sel[3])
      code = 3'b011;
    else if (sel[4])
      code = 3'b100;
    else if (sel[5])
      code = 3'b101;
    else if (sel[6])
      code = 3'b110;
    else if (sel[7])
      code = 3'b111;
    else
      code = 3'bxxx;
  end
endmodule
