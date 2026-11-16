// ============================================================================
//  DE2 top level - Example 17: 4-bit Up Accumulator with Asynchronous Clear
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    KEY[0]  clk (manual clock: press = add SW[3:0] into accumulator)
//    KEY[1]  clr (press to asynchronously clear accumulator to 0)
//    KEY[3]  hold to show student ID on HEX7..HEX0
//    SW[3:0] input increment d (displayed on HEX4)
//    HEX0    accumulator total q
//    LEDR[3:0] accumulator bits q
//    LEDR[17:14] input d (SW[3:0])
//    LEDG[0] clock indicator
//    LEDG[1] clr indicator
// ============================================================================
module de2_top_ex17 #(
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
  wire [3:0] d = SW[3:0];
  wire [3:0] q;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  accum_behav dut (
    .clk(clk),
    .clr(clr),
    .d(d),
    .q(q)
  );

  // ---- outputs ----
  assign LEDR = {d, 10'b0, q};
  assign LEDG = {clk, 6'b0, clr, clk};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({12'b0, d, 12'b0, q}),
    .on(8'b0001_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
