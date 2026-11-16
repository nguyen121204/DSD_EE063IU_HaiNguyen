// ============================================================================
//  DE2 top level - Example 6: 4-bit Latch with Inverted Gate and Asynchronous Preset
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[3:0]   d (4-bit data input)
//    SW[4]     g (inverted gate: 0 -> transparent, 1 -> hold)
//    SW[5]     pre (asynchronous preset: 1 -> force q=4'b1111)
//    KEY[3]    hold to show student ID on HEX7..HEX0
//    LEDR[3:0] q output (4 bits)
//    HEX0      q output (0..F)
//    LEDG[0]   transparent indicator (~g)
//    LEDG[1]   pre indicator
// ============================================================================
module de2_top_ex06 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire [3:0] d   = SW[3:0];
  wire       g   = SW[4];
  wire       pre = SW[5];
  wire [3:0] q;

  // ---- device under test: behavioral model ----
  latch4_ng_pre_behav dut (
    .g(g),
    .d(d),
    .pre(pre),
    .q(q)
  );

  // ---- outputs ----
  assign LEDR = {14'b0, q};
  assign LEDG = {7'b0, pre, ~g};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({28'b0, q}),
    .on(8'b0000_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
