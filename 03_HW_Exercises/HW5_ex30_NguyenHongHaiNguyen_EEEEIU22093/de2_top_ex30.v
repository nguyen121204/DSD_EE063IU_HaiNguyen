// ============================================================================
//  DE2 top level - Example 30: 3-to-8 Decoder with Don't Care States
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[2:0]   select input sel (0..7)
//    HEX4      select input sel (0..7)
//    HEX1..0   decoder output res in hex
//    LEDR[7:0] decoded bits res (for 0..5, one-hot LED lights up)
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex30 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire [2:0] sel = SW[2:0];
  wire [7:0] res;

  // ---- device under test: behavioral model ----
  dec8_dc_behav dut (
    .sel(sel),
    .res(res)
  );

  // ---- outputs ----
  assign LEDR = {10'b0, res};
  assign LEDG = 9'b0;

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({12'b0, 1'b0, sel, 8'b0, res}),
    .on(8'b0001_0011),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
