// ============================================================================
//  DE2 top level - Example 3: 4-bit Register with Positive-Edge Clock, Asynchronous Set and Clock Enable
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[3:0]   d (4-bit data input)
//    SW[4]     ce (clock enable)
//    KEY[1]    pre (asynchronous preset: pressed = 1)
//    KEY[0]    clk (manual clock: press = rising edge)
//    KEY[3]    hold to show student ID on HEX7..HEX0
//    LEDR[3:0] q output (4 bits)
//    HEX0      q output (hex digit 0..F)
//    LEDG[8]   clock indicator
//    LEDG[0]   ce indicator
// ============================================================================
module de2_top_ex03 #(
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
  wire [3:0] d = SW[3:0];
  wire ce = SW[4];
  wire pre = ~KEY[1];
  wire [3:0] q;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  reg4_aset_ce_behav dut (
    .clk(clk),
    .d(d),
    .ce(ce),
    .pre(pre),
    .q(q)
  );

  // ---- outputs ----
  assign LEDR = {14'b0, q};
  assign LEDG = {clk, 7'b0, ce};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({28'b0, q}),
    .on(8'b0000_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
