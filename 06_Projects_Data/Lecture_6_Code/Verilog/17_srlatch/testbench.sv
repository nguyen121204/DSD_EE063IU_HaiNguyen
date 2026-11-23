`timescale 1ns/1ps
module tb;
  reg s, r;
  wire [1:0] o1, o2, o3;                 // {q, qn}
  reg  [1:0] exp;
  integer k, err = 0;
  reg [1:0] seq [0:7];
  sr_latch_str u1(s, r, o1[1], o1[0]);
  sr_latch_df  u2(s, r, o2[1], o2[0]);
  sr_latch_beh u3(s, r, o3[1], o3[0]);
  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    // sequence of {s, r}: reset, hold, set, hold, reset, hold, invalid, reset
    seq[0]=2'b01; seq[1]=2'b00; seq[2]=2'b10; seq[3]=2'b00;
    seq[4]=2'b01; seq[5]=2'b00; seq[6]=2'b11; seq[7]=2'b01;
    exp = 2'b01;
    $display(" s r | q qn (str) (df) (beh) | expected | check");
    for (k = 0; k < 8; k = k + 1) begin
      {s, r} = seq[k]; #10;
      case ({s, r}) 2'b01: exp = 2'b01;  2'b10: exp = 2'b10;  2'b11: exp = 2'b00;  default: ; endcase
      $display(" %b %b |      %b    %b    %b   |    %b    | %s", s, r, o1, o2, o3, exp,
               (o1==exp && o2==exp && o3==exp) ? "PASS" : "FAIL");
      if (o1!=exp || o2!=exp || o3!=exp) err = err + 1;
    end
    $display("Errors = %0d", err);
    $finish;
  end
endmodule
