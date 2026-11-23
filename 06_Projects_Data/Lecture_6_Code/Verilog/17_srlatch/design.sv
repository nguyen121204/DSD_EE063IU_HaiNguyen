`timescale 1ns/1ps
// SR latch built from two cross-coupled NOR gates
// s r : 00 hold | 01 reset (q=0) | 10 set (q=1) | 11 invalid (q = qn = 0)
module sr_latch_str(input s, r, output q, qn);
  nor g1(q,  r, qn);
  nor g2(qn, s, q);
endmodule

module sr_latch_df(input s, r, output q, qn);
  assign q  = ~(r | qn);
  assign qn = ~(s | q);
endmodule

module sr_latch_beh(input s, r, output reg q, qn);
  always @(*) begin
    case ({s, r})
      2'b00: ;                                   // hold: keep old value
      2'b01: begin q = 1'b0; qn = 1'b1; end      // reset
      2'b10: begin q = 1'b1; qn = 1'b0; end      // set
      2'b11: begin q = 1'b0; qn = 1'b0; end      // invalid (forbidden)
    endcase
  end
endmodule
