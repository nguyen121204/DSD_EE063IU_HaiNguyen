// ============================================================================
//  DE2 top level - Example 5: D Latch with Positive Gate and Asynchronous Clear
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[0]   d (data input)
//    SW[1]   g (positive gate enable: 1 -> transparent)
//    SW[2]   clr (asynchronous clear: 1 -> force q=0)
//    KEY[3]  hold to show student ID on HEX7..HEX0
//    LEDR[0] q output
//    LEDG[0] g indicator
//    LEDG[1] clr indicator
// ============================================================================
module de2_top_ex05 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire d   = SW[0];
  wire g   = SW[1];
  wire clr = SW[2];
  wire q;

  // ---- device under test: behavioral model ----
  latch_clr_behav dut (
    .g(g),
    .d(d),
    .clr(clr),
    .q(q)
  );

  // ---- outputs ----
  assign LEDR = {17'b0, q};
  assign LEDG = {7'b0, clr, g};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({28'b0, 3'b0, q}),
    .on(8'b0000_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
