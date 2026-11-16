// ============================================================================
//  DE2 top level - Example 31: 8-to-3 Priority Encoder
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[7:0]   priority request inputs sel[7:0] (sel[0] has highest priority)
//    HEX0      encoded output code (0..7)
//    LEDR[7:0] request inputs sel[7:0]
//    LEDR[17:15] encoded output code[2:0]
//    LEDG[0]   valid indicator (|sel)
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex31 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire [7:0] sel = SW[7:0];
  wire [2:0] code;

  // ---- device under test: behavioral model ----
  prio_enc_behav dut (
    .sel(sel),
    .code(code)
  );

  wire valid = |sel;

  // ---- outputs ----
  assign LEDR = {code, 7'b0, sel};
  assign LEDG = {8'b0, valid};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({28'b0, 1'b0, code}),
    .on(valid ? 8'b0000_0001 : 8'b0000_0000),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
