module alu4 (input [3:0] a, b, input [2:0] op,
             output reg [3:0] y,
             output reg carry, output zero);
  always @(*) begin
    carry = 1'b0;
    case (op)
      3'b000: {carry, y} = a + b;
      3'b001: {carry, y} = a + {1'b0, ~b} + 1; // 4-bit ~b!
      3'b010: y = a & b;
      3'b011: y = a | b;
      3'b100: y = a ^ b;
      3'b101: y = ~a;
      3'b110: {carry, y} = {a, 1'b0};
      default: begin y = a >> 1; carry = a[0]; end
    endcase
  end
  assign zero = (y == 4'b0000);
endmodule
