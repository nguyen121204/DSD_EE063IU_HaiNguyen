// ============================================================================
//  DE2 top level - Example 8: Tri-State Element Using a Concurrent Assignment
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[0]    ia (Driver A input)
//    SW[1]    ta (Driver A tri-state: 0 = enable, 1 = high-Z)
//    SW[2]    ib (Driver B input)
//    SW[3]    tb (Driver B tri-state: 0 = enable, 1 = high-Z)
//    KEY[3]   hold to show student ID on HEX7..HEX0
//    LEDR[0]  bus resolved output
//    LEDG[0]  A enabled indicator (~ta)
//    LEDG[1]  B enabled indicator (~tb)
//    LEDR[17] contention warning (~ta & ~tb & (ia != ib))
// ============================================================================
module de2_top_ex08 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire ia = SW[0];
  wire ta = SW[1];
  wire ib = SW[2];
  wire tb = SW[3];

  wire en_a = ~ta;
  wire en_b = ~tb;

  wire contention = en_a & en_b & (ia != ib);

  wire bus_val = contention ? 1'b0 :
                 en_a       ? ia   :
                 en_b       ? ib   : 1'b0;

  assign LEDR = {contention, 16'b0, bus_val};
  assign LEDG = {7'b0, en_b, en_a};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({28'b0, 3'b0, bus_val}),
    .on(8'b0000_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
