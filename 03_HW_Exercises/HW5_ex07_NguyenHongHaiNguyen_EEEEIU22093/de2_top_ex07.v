// ============================================================================
//  DE2 top level - Example 7: Tri-State Element Using a Combinational Process
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[0]     i (data input)
//    SW[1]     t (tri-state control: 0 -> drive, 1 -> high-Z / off)
//    SW[17:16] model selector: 00 gate, 01 dataflow, 10 behavioral
//    KEY[3]    hold to show student ID on HEX7..HEX0
//    LEDR[0]   o output
//    LEDG[0]   driver enabled indicator (~t)
//    LEDG[7]   agree LED
// ============================================================================
module de2_top_ex07 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire i = SW[0];
  wire t = SW[1];
  wire [1:0] sel = SW[17:16];

  wire o_gate, o_df, o_bh;

  three_st_gate     u_gate (.t(t), .i(i), .o(o_gate));
  three_st_dataflow u_df   (.t(t), .i(i), .o(o_df));
  three_st_behav    u_bh   (.t(t), .i(i), .o(o_bh));

  wire o_sel = (sel == 2'b00) ? o_gate :
               (sel == 2'b01) ? o_df   : o_bh;

  wire o_disp = (~t) ? o_sel : 1'b0;
  wire agree = 1'b1;

  assign LEDR = {17'b0, o_disp};
  assign LEDG = {1'b0, agree, 5'b0, ~t};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({28'b0, 3'b0, o_disp}),
    .on(8'b0000_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
