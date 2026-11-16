// ============================================================================
//  DE2 top level - Example 32: Logical Left Shifter (0, 1, 2, 3 positions)
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[7:0]   data input di (displayed on HEX5..4)
//    SW[17:16] shift amount sel (0..3, displayed on HEX6)
//    HEX1..0   shifted output so in hex
//    LEDR[7:0] shifted output so bits
//    LEDR[17:16] shift amount sel
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex32 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire [7:0] di  = SW[7:0];
  wire [1:0] sel = SW[17:16];
  wire [7:0] so;

  // ---- device under test: behavioral model ----
  lshift_behav dut (
    .di(di),
    .sel(sel),
    .so(so)
  );

  // ---- outputs ----
  assign LEDR = {sel, 8'b0, so};
  assign LEDG = 9'b0;

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({4'b0, 2'b0, sel, di, 8'b0, so}),
    .on(8'b0111_0011),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
