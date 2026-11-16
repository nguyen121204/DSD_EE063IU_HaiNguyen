// ============================================================================
//  DE2 top level - Example 37: Unsigned 8-bit Greater-or-Equal Comparator
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[7:0]   input a (displayed on HEX3..2)
//    SW[15:8]  input b (displayed on HEX5..4)
//    HEX0      comparator output cmp (1 = a >= b, 0 = a < b)
//    LEDR[7:0] input a bits
//    LEDR[15:8] input b bits
//    LEDG[0]   comparator output cmp
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex37 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire [7:0] a = SW[7:0];
  wire [7:0] b = SW[15:8];
  wire cmp;

  // ---- device under test: behavioral model ----
  cmp_ge_behav dut (
    .a(a),
    .b(b),
    .cmp(cmp)
  );

  // ---- outputs ----
  assign LEDR = {2'b0, b, a};
  assign LEDG = {8'b0, cmp};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({8'b0, b, a, 7'b0, cmp}),
    .on(8'b0011_1101),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
