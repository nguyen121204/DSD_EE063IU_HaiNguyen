import os

path = r'C:\THIS PC\My PC\DSD\run_ex.py'
with open(path, 'r', encoding='utf-8') as f:
    c = f.read()

ex39_code = '''    elif ex_num == 39:
        top_code = """// ============================================================================
//  DE2 top level - Example 39: Pipelined 18x18 Multiplier (Outside always block)
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[7:0]   input a (displayed on HEX1..0)
//    SW[15:8]  input b (displayed on HEX3..2)
//    HEX7..4   pipelined product mult[15:0] (16 bits)
//    CLOCK_50  50MHz on-board clock drives pipeline registers
//    LEDR[17:0] SW switches
//    LEDG[8:0] mult[8:0]
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex39 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire [17:0] a = {10'b0, SW[7:0]};
  wire [17:0] b = {10'b0, SW[15:8]};
  wire [35:0] mult;

  // ---- device under test: behavioral model ----
  mult_p1_behav dut (
    .clk(CLOCK_50),
    .a(a),
    .b(b),
    .mult(mult)
  );

  // ---- outputs ----
  assign LEDR = SW;
  assign LEDG = mult[8:0];

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({mult[15:0], b[7:0], a[7:0]}),
    .on(8'b1111_1111),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex39"
        success = run_example(39, top_code, top_name)
        if success:
            print("EX39 READY!")
'''

target = '        if success:\n            print("EX38 READY!")\n'
if target in c and 'ex_num == 39' not in c:
    new_c = c.replace(target, target + '\n' + ex39_code)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(new_c)
    print("Ex 39 added successfully to run_ex.py!")
else:
    print("Ex 39 already present or target not found!")
