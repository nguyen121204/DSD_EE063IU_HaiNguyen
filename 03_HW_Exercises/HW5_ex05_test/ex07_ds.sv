`timescale 1ns/1ps
module three_st_gate (input t, input i, output o);
  bufif0 b1 (o, i, t);
endmodule

module three_st_dataflow (input t, input i, output o);
  assign o = (~t) ? i : 1'bz;
endmodule

module three_st_behav (input t, input i, output reg o);
  always @(t or i) begin
    if (~t)
      o = i;
    else
      o = 1'bZ;
  end
endmodule
