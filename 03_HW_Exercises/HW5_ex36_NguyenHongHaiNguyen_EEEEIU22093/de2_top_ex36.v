// ============================================================================
//  DE2 top level - Example 36: 8-bit Adder / Subtractor
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[7:0]   input a (displayed on HEX3..2)
//    SW[15:8]  input b (displayed on HEX5..4)
//    SW[16]    operation oper (0 = a + b, 1 = a - b, displayed on HEX6)
//    HEX1..0   result res in hex
//    LEDR[7:0] result res bits
//    LEDG[0]   subtraction indicator (oper)
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex36 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire [7:0] a    = SW[7:0];
  wire [7:0] b    = SW[15:8];
  wire       oper = SW[16];
  wire [7:0] res;

  // ---- device under test: behavioral model ----
  addsub_behav dut (
    .a(a),
    .b(b),
    .oper(oper),
    .res(res)
  );

  // ---- outputs ----
  assign LEDR = {1'b0, oper, b[7:0], res};
  assign LEDG = {8'b0, oper};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({4'b0, 3'b0, oper, b, a, res}),
    .on(8'b0111_1111),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
