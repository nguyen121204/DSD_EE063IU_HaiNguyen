// ============================================================================
//  DE2 top level - Example 25: 8-bit Shift Register Left/Right (Bidirectional)
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    KEY[0]    clk (manual clock: press = shift one bit)
//    KEY[3]    hold to show student ID on HEX7..HEX0
//    SW[0]     serial input bit si
//    SW[1]     direction left_right (0 = Shift Left, 1 = Shift Right)
//    HEX5      direction left_right (0 or 1)
//    HEX4      serial input bit si (0 or 1)
//    HEX1..0   shift register output po in hex
//    LEDR[7:0] shift register bits
//    LEDG[0]   si indicator
//    LEDG[1]   left_right indicator
//    LEDG[8]   clock indicator
// ============================================================================
module de2_top_ex25 #(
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
  wire si         = SW[0];
  wire left_right = SW[1];
  wire [7:0] po;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  sh_lr_behav dut (
    .clk(clk),
    .si(si),
    .left_right(left_right),
    .po(po)
  );

  // ---- outputs ----
  assign LEDR = {10'b0, po};
  assign LEDG = {clk, 6'b0, left_right, si};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({8'b0, 3'b0, left_right, 3'b0, si, 8'b0, po}),
    .on(8'b0011_0011),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
