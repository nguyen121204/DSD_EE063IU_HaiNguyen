// ============================================================================
//  DE2 top level - Example 20: 8-bit Shift Register with Asynchronous Clear
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    KEY[0]    clk (manual clock: press = shift one bit in)
//    KEY[1]    clr (press to asynchronously clear shift register to 0)
//    KEY[3]    hold to show student ID on HEX7..HEX0
//    SW[0]     serial input bit si (0 or 1)
//    HEX4      si (0 or 1)
//    HEX1..0   8-bit shift register content in hex
//    LEDR[7:0] 8-bit shift register content bits
//    LEDR[17]  serial output bit so
//    LEDG[0]   si indicator
//    LEDG[1]   clr indicator
//    LEDG[8]   clock indicator
// ============================================================================
module de2_top_ex20 #(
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
  wire si = SW[0];
  wire so;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  sh_aclr_behav dut (
    .clk(clk),
    .clr(clr),
    .si(si),
    .so(so)
  );

  // Mirror internal state
  reg [7:0] shift_reg = 8'b0;
  always @(posedge clk or posedge clr) begin
    if (clr)
      shift_reg <= 8'b0;
    else
      shift_reg <= {shift_reg[6:0], si};
  end

  // ---- outputs ----
  assign LEDR = {so, 9'b0, shift_reg};
  assign LEDG = {clk, 6'b0, clr, si};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({12'b0, 3'b0, si, 8'b0, shift_reg}),
    .on(8'b0001_0011),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
