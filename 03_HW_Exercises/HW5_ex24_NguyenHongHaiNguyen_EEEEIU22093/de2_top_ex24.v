// ============================================================================
//  DE2 top level - Example 24: 8-bit Shift Register with Synchronous Load (PISO)
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    KEY[0]    clk (manual clock: press = shift or sync load)
//    KEY[1]    sload (hold/press = synchronously load parallel data SW[7:0] on clk)
//    KEY[3]    hold to show student ID on HEX7..HEX0
//    SW[7:0]   parallel load data d (displayed on HEX5..HEX4)
//    SW[8]     serial input bit si
//    HEX5..4   parallel input data d in hex
//    HEX1..0   shift register contents in hex
//    LEDR[7:0] shift register bits
//    LEDR[17]  serial output bit so
//    LEDG[0]   sload indicator
//    LEDG[8]   clock indicator
// ============================================================================
module de2_top_ex24 #(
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
  wire sload = ~KEY[1];
  wire si    = SW[8];
  wire [7:0] d = SW[7:0];
  wire so;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  sh_sload_behav dut (
    .clk(clk),
    .sload(sload),
    .si(si),
    .d(d),
    .so(so)
  );

  // Mirror internal state
  reg [7:0] shift_reg = 8'b0;
  always @(posedge clk) begin
    if (sload)
      shift_reg <= d;
    else
      shift_reg <= {shift_reg[6:0], si};
  end

  // ---- outputs ----
  assign LEDR = {so, 9'b0, shift_reg};
  assign LEDG = {clk, 6'b0, sload, clk};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({8'b0, d, 8'b0, shift_reg}),
    .on(8'b0011_0011),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
