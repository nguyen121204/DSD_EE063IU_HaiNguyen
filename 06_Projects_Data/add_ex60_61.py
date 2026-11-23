import os

path = r'C:\THIS PC\My PC\DSD\run_ex.py'
with open(path, 'r', encoding='utf-8') as f:
    c = f.read()

ex60_61_code = '''    elif ex_num == 60:
        top_code = """// ============================================================================
//  DE2 top level - Example 60: Finite State Machine (Two always blocks)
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
module de2_top_ex60 #(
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
  fsm2_behav dut (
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
"""
        top_name = "de2_top_ex60"
        success = run_example(60, top_code, top_name)
        if success:
            print("EX60 READY!")

    elif ex_num == 61:
        top_code = """// ============================================================================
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
"""
        top_name = "de2_top_ex61"
        success = run_example(61, top_code, top_name)
        if success:
            print("EX61 READY!")
'''

target = '        if success:\n            print("EX59 READY!")\n'
if target in c and 'ex_num == 60' not in c:
    new_c = c.replace(target, target + '\n' + ex60_61_code)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(new_c)
    print("Ex 60 and 61 added successfully to run_ex.py!")
else:
    print("Target not found or already added!")
