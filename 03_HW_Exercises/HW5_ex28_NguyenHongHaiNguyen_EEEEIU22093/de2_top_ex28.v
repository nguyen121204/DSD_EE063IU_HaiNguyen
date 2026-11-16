// ============================================================================
//  DE2 top level - Example 28: 4-to-1 Multiplexer with Incomplete Specification
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[3:0]   data inputs a, b, c, d
//    SW[17:16] select inputs s[1:0]
//    HEX4      select lines s[1:0] (displays 0..3)
//    HEX0      multiplexer output o (0 or 1, latched when s=11)
//    LEDR[3:0] data inputs a, b, c, d
//    LEDR[17:16] select lines s[1:0]
//    LEDG[0]   multiplexer output o
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex28 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire a = SW[0];
  wire b = SW[1];
  wire c = SW[2];
  wire d = SW[3];
  wire [1:0] s = SW[17:16];
  wire o;

  // ---- device under test: behavioral model ----
  mux3_latch_behav dut (
    .a(a), .b(b), .c(c), .d(d),
    .s(s),
    .o(o)
  );

  // ---- outputs ----
  assign LEDR = {s, 12'b0, d, c, b, a};
  assign LEDG = {8'b0, o};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({12'b0, 2'b0, s, 12'b0, 3'b0, o}),
    .on(8'b0001_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
