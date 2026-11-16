// ============================================================================
//  DE2 top level - Example 21: 8-bit Shift Register with Synchronous Set
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    KEY[0]    clk (manual clock: press = shift one bit in or sync set)
//    KEY[3]    hold to show student ID on HEX7..HEX0
//    SW[0]     serial input bit si (0 or 1)
//    SW[1]     sync set bit s (1 = set all to 1s on clk edge)
//    HEX5      s (0 or 1)
//    HEX4      si (0 or 1)
//    HEX1..0   8-bit shift register content in hex
//    LEDR[7:0] 8-bit shift register content bits
//    LEDR[17]  serial output bit so
//    LEDG[0]   si indicator
//    LEDG[1]   s indicator
//    LEDG[8]   clock indicator
// ============================================================================
module de2_top_ex21 #(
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
  wire si = SW[0];
  wire s  = SW[1];
  wire so;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  sh_sset_behav dut (
    .clk(clk),
    .s(s),
    .si(si),
    .so(so)
  );

  // Mirror internal state
  reg [7:0] shift_reg = 8'b0;
  always @(posedge clk) begin
    if (s)
      shift_reg <= 8'b11111111;
    else
      shift_reg <= {shift_reg[6:0], si};
  end

  // ---- outputs ----
  assign LEDR = {so, 9'b0, shift_reg};
  assign LEDG = {clk, 6'b0, s, si};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({8'b0, 3'b0, s, 3'b0, si, 8'b0, shift_reg}),
    .on(8'b0011_0011),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
