// ============================================================================
//  DE2 top level - Example 61: Finite State Machine (Three always blocks)
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    KEY[0]    clk (step clock on button press)
//    KEY[1]    reset (active low)
//    SW[0]     input x1
//    HEX4      input x1
//    HEX0      output outp
//    LEDG[0]   output outp
//    LEDR[0]   input x1
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex61 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire clk   = ~KEY[0];
  wire reset = ~KEY[1];
  wire x1    = SW[0];
  wire outp;

  // ---- device under test: behavioral model ----
  fsm3_behav dut (
    .clk(clk),
    .reset(reset),
    .x1(x1),
    .outp(outp)
  );

  // ---- outputs ----
  assign LEDR = SW;
  assign LEDG = {8'b0, outp};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({8'b0, 7'b0, x1, 12'b0, 3'b0, outp}),
    .on(8'b0001_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
