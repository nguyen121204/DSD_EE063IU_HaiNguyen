// ============================================================================
//  DE2 top level - Example 11: 4-bit Unsigned Up Counter with Asynchronous Load
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    KEY[0]  clk (manual clock: press = one count up)
//    KEY[1]  load (hold to asynchronously load SW[3:0] into counter)
//    SW[3:0] d (4-bit data to load)
//    KEY[3]  hold to show student ID on HEX7..HEX0
//    HEX0    counter value q (0..F)
//    HEX4    load input value d (0..F)
//    LEDR[3:0] counter bits q
//    LEDG[8] clock indicator
//    LEDG[1] load indicator
// ============================================================================
module de2_top_ex11 #(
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
  wire load = ~KEY[1];
  wire [3:0] d = SW[3:0];
  wire [3:0] q;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  cnt_aload_behav dut (
    .clk(clk),
    .load(load),
    .d(d),
    .q(q)
  );

  // ---- outputs ----
  assign LEDR = {14'b0, q};
  assign LEDG = {clk, 6'b0, load, 1'b0};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({12'b0, d, 12'b0, q}),
    .on(8'b0001_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
