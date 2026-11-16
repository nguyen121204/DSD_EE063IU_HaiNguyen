// ============================================================================
//  DE2 top level - Example 14: 4-bit Unsigned Up/Down Counter with Asynchronous Clear
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    KEY[0]  clk (manual clock: press = one step)
//    KEY[1]  clr (press to asynchronously clear counter to 0)
//    SW[0]   up_down (direction: 1 = UP, 0 = DOWN)
//    KEY[3]  hold to show student ID on HEX7..HEX0
//    HEX0    counter value q (0..F)
//    LEDR[3:0] counter bits q
//    LEDG[8] clock indicator
//    LEDG[0] up_down indicator (1 = UP)
// ============================================================================
module de2_top_ex14 #(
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
  wire clr = ~KEY[1];
  wire up_down = SW[0];
  wire [3:0] q;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  cnt_updn_behav dut (
    .clk(clk),
    .clr(clr),
    .up_down(up_down),
    .q(q)
  );

  // ---- outputs ----
  assign LEDR = {14'b0, q};
  assign LEDG = {clk, 7'b0, up_down};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({28'b0, q}),
    .on(8'b0000_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
