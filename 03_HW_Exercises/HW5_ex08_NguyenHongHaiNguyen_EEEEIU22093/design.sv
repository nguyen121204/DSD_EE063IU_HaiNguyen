`timescale 1ns/1ps
module three_st2_gate     (input t, input i, output o);
  bufif0 b1 (o, i, t);
endmodule

module three_st2_dataflow (input t, input i, output o);
  assign o = (~t) ? i : 1'bZ;
endmodule

module three_st2_behav    (input t, input i, output reg o);
  always @*
    if (~t) o = i;
    else    o = 1'bz;
endmodule
