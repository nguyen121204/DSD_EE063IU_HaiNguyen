module majority (input a, b, c, output reg y);
  always @(*) begin
    case ({a, b, c})
      3'b011, 3'b101, 3'b110, 3'b111: y = 1'b1;
      default:                         y = 1'b0;
    endcase
  end
endmodule
