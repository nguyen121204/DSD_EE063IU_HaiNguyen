// ============================================================================
//  DE2 top level - Example 35: 8-bit Adder with Carry-In and Carry-Out
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[7:0]   input a (displayed on HEX3..2)
//    SW[15:8]  input b (displayed on HEX5..4)
//    SW[16]    carry-in ci (displayed on HEX6)
//    HEX1..0   sum output in hex
//    HEX7      carry-out co (0 or 1)
//    LEDR[7:0] sum output bits
//    LEDG[0]   carry-out co
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex35 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire [7:0] a  = SW[7:0];
  wire [7:0] b  = SW[15:8];
  wire       ci = SW[16];
  wire [7:0] sum;
  wire       co;

  // ---- device under test: behavioral model ----
  add_cico_behav dut (
    .a(a),
    .b(b),
    .ci(ci),
    .sum(sum),
    .co(co)
  );

  // ---- outputs ----
  assign LEDR = {co, ci, b[7:0], sum};
  assign LEDG = {8'b0, co};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({3'b0, co, 3'b0, ci, b, a, sum}),
    .on(8'b1111_1111),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
