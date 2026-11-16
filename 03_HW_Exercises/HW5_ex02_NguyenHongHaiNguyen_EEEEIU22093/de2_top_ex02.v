// ============================================================================
//  DE2 top level - Example 2: D Flip-Flop with Positive-Edge Clock and Clock Enable
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[0]   d input
//    SW[1]   ce (clock enable)
//    KEY[0]  clk (manual clock: press = rising edge)
//    KEY[3]  hold to show student ID on HEX7..HEX0
//    LEDR[0] q output
//    LEDG[8] clock indicator
//    LEDG[0] ce indicator
// ============================================================================
module de2_top_ex02 #(
  parameter AUTO_CLOCK = 0,
  parameter integer DIV = 25_000_000,
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire clk;
  wire d  = SW[0];
  wire ce = SW[1];
  wire q;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  flop_ce_behav dut (
    .clk(clk),
    .d(d),
    .ce(ce),
    .q(q)
  );

  // ---- outputs ----
  assign LEDR = {17'b0, q};
  assign LEDG = {clk, 7'b0, ce};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({28'b0, 3'b0, q}),
    .on(8'b0000_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
