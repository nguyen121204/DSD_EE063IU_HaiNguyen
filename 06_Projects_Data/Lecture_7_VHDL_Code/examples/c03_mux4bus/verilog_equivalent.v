module mux4bus (input [3:0] i0, i1, i2, i3,
                input [1:0] s,
                output reg [3:0] y);
  always @(*)
    case (s)
      2'b00:   y = i0;
      2'b01:   y = i1;
      2'b10:   y = i2;
      default: y = i3;
    endcase
endmodule
