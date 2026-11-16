`timescale 1ns/1ps

// hex7seg: active-low 7-segment decoder for one hexadecimal digit
module hex7seg (input      [3:0] hex,
                output reg [6:0] seg);
  always @(*)
    case (hex)
      4'h0: seg = 7'b1000000;
      4'h1: seg = 7'b1111001;
      4'h2: seg = 7'b0100100;
      4'h3: seg = 7'b0110000;
      4'h4: seg = 7'b0011001;
      4'h5: seg = 7'b0010010;
      4'h6: seg = 7'b0000010;
      4'h7: seg = 7'b1111000;
      4'h8: seg = 7'b0000000;
      4'h9: seg = 7'b0010000;
      4'hA: seg = 7'b0001000;
      4'hB: seg = 7'b0000011;
      4'hC: seg = 7'b1000110;
      4'hD: seg = 7'b0100001;
      4'hE: seg = 7'b0000110;
      4'hF: seg = 7'b0001110;
      default: seg = 7'b1111111;
    endcase
endmodule

// key_pulse: generates one clock-wide enable pulse per key press
module key_pulse (input clk, rst_n, key_n,
                  output pulse, pressed);
  reg [1:0] sync;
  reg       last;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) sync <= 2'b11;
    else        sync <= {sync[0], key_n};
  wire key_down = ~sync[1];
  always @(posedge clk or negedge rst_n)
    if (!rst_n) last <= 1'b0;
    else        last <= key_down;
  assign pulse   = key_down & ~last;
  assign pressed = key_down;
endmodule
