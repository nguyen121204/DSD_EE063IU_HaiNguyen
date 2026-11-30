// ============================================================================
//  de2_lib.v  --  Helper modules for running DSD examples on the Altera DE2 / DE2-115
//  (Quartus II / Quartus Prime Lite Edition)
//  Board conventions: KEY[3:0] = 0 when pressed (debounced push-buttons)
//                     SW[17:0] = 1 when switched up
//                     LEDR/LEDG = 1 -> LED on
//                     HEX0..HEX7 segments are ACTIVE LOW, bit 0 = a ... bit 6 = g
// ============================================================================

`timescale 1ns/1ps

// ---------------------------------------------------------------------------
// Hex digit -> 7-segment pattern (active low)
// ---------------------------------------------------------------------------
module hex7seg (input [3:0] x, input blank, output reg [6:0] seg);
  always @* begin
    if (blank) seg = 7'b1111111;
    else case (x)                    //  gfedcba
      4'h0: seg = 7'b1000000;   4'h1: seg = 7'b1111001;
      4'h2: seg = 7'b0100100;   4'h3: seg = 7'b0110000;
      4'h4: seg = 7'b0011001;   4'h5: seg = 7'b0010010;
      4'h6: seg = 7'b0000010;   4'h7: seg = 7'b1111000;
      4'h8: seg = 7'b0000000;   4'h9: seg = 7'b0010000;
      4'hA: seg = 7'b0001000;   4'hB: seg = 7'b0000011;
      4'hC: seg = 7'b1000110;   4'hD: seg = 7'b0100001;
      4'hE: seg = 7'b0000110;   default: seg = 7'b0001110;   // F
    endcase
  end
endmodule

// ---------------------------------------------------------------------------
// Eight-digit display with student-ID override.
//   val[31:0]  : value shown on HEX7..HEX0 (4 bits per digit)
//   on[7:0]    : digit enable (0 = digit blank)
//   show_id    : 1 -> display the 8 least-significant digits of STUDENT_ID
//   STUDENT_ID : write your ID as hex digits: e.g. ID 22093 -> 32'h00022093
// ---------------------------------------------------------------------------
module de2_hex8 #(parameter [31:0] STUDENT_ID = 32'h00022093)
  (input [31:0] val, input [7:0] on, input show_id,
   output [6:0] HEX0, output [6:0] HEX1, output [6:0] HEX2, output [6:0] HEX3,
   output [6:0] HEX4, output [6:0] HEX5, output [6:0] HEX6, output [6:0] HEX7);

  wire [31:0] v = show_id ? STUDENT_ID : val;
  wire [7:0]  e = show_id ? 8'hFF      : on;
  hex7seg d0 (.x(v[ 3: 0]), .blank(~e[0]), .seg(HEX0));
  hex7seg d1 (.x(v[ 7: 4]), .blank(~e[1]), .seg(HEX1));
  hex7seg d2 (.x(v[11: 8]), .blank(~e[2]), .seg(HEX2));
  hex7seg d3 (.x(v[15:12]), .blank(~e[3]), .seg(HEX3));
  hex7seg d4 (.x(v[19:16]), .blank(~e[4]), .seg(HEX4));
  hex7seg d5 (.x(v[23:20]), .blank(~e[5]), .seg(HEX5));
  hex7seg d6 (.x(v[27:24]), .blank(~e[6]), .seg(HEX6));
  hex7seg d7 (.x(v[31:28]), .blank(~e[7]), .seg(HEX7));
endmodule

// ---------------------------------------------------------------------------
// Clock source for the example under test.
//   AUTO = 0 : manual clock - one rising edge each time KEY[0] is pressed
//   AUTO = 1 : free-running slow clock = CLOCK_50 / (2*DIV)  (DIV=25e6 -> 1 Hz)
// The DE2 push-buttons are debounced on the board, so KEY[0] may be used as a
// (slow) clock directly.
// ---------------------------------------------------------------------------
module clock_source #(parameter AUTO = 0, parameter integer DIV = 25_000_000)
  (input CLOCK_50, input key0_n, output clk);
  reg [31:0] cnt  = 0;
  reg        slow = 0;
  always @(posedge CLOCK_50)
    if (cnt == DIV - 1) begin cnt <= 0; slow <= ~slow; end
    else                      cnt <= cnt + 1;
  assign clk = AUTO ? slow : ~key0_n;          // pressed key -> clk = 1
endmodule
