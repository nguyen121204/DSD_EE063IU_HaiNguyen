module barrel8 (input [7:0] d, input [2:0] sh,
                output [7:0] y);
  wire [15:0] dd = {d, d} << sh;  // shift a doubled copy
  assign y = dd[15:8];
endmodule
