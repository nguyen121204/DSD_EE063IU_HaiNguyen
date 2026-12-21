// ============================================================================
//  DSD Lab 2 - Experiment 1 : Hex-to-7-segment decoder and multi-digit display
//  Board : Terasic DE2-115 (Cyclone IV E EP4CE115F29C7)
// ============================================================================

// ---------------------------------------------------------------------------
// hex7seg : 4-bit hex digit -> 7-segment pattern, ACTIVE LOW (0 = segment on)
//           seg[0] = a, seg[1] = b, ... seg[6] = g
// ---------------------------------------------------------------------------
module hex7seg (input [3:0] hex, output reg [6:0] seg);
  always @(*) begin
    case (hex)                  //  gfedcba
      // TODO: Complete the 16 rows of the truth table (active-low patterns 0..F) and a
      //       default branch.

      default: seg = 7'b1111111;
    endcase
  end
endmodule

// ---------------------------------------------------------------------------
// Top level: HEX3..HEX0 show SW[15:0] as four hex digits,
//            HEX7..HEX4 show the last four digits of the student ID,
//            SW[17] = 1 blanks the switch digits (test of an enable input).
// ---------------------------------------------------------------------------
module lab2_ex1 #(parameter [15:0] STUDENT_ID = 16'h1234)   // last 4 ID digits
  (input         CLOCK_50,
   input  [3:0]  KEY,
   input  [17:0] SW,
   output [17:0] LEDR,
   output [8:0]  LEDG,
   output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);

  wire [6:0] s0, s1, s2, s3;

  assign LEDR = SW;                 // switch monitor
  assign LEDG = 9'b0;

  // TODO: Instantiate four hex7seg decoders for SW[3:0], SW[7:4], SW[11:8], SW[15:12]
  //       (outputs s0..s3) and four for the ID digits (HEX4..HEX7).


  // blanking: all segments off (1) when SW[17] = 1
  // TODO: Drive HEX0..HEX3 with s0..s3, or with 7'b1111111 (blank) when SW[17] = 1.

endmodule
