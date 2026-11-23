import os

path = r'C:\THIS PC\My PC\DSD\run_ex.py'
with open(path, 'r', encoding='utf-8') as f:
    c = f.read()

ex38_code = '''    elif ex_num == 38:
        top_code = """// ============================================================================
//  DE2 top level - Example 38: Unsigned 8x4-bit Multiplier
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[7:0]   input a (displayed on HEX5..4)
//    SW[11:8]  input b (displayed on HEX6)
//    HEX2..0   product res = a * b (12 bits)
//    LEDR[7:0] input a bits
//    LEDR[11:8] input b bits
//    LEDG[7:0] product lower byte
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex38 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire [7:0]  a = SW[7:0];
  wire [3:0]  b = SW[11:8];
  wire [11:0] res;

  // ---- device under test: behavioral model ----
  mul8x4_behav dut (
    .a(a),
    .b(b),
    .res(res)
  );

  // ---- outputs ----
  assign LEDR = {6'b0, b, a};
  assign LEDG = {1'b0, res[7:0]};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({4'b0, b, a, 4'b0, res}),
    .on(8'b0111_0111),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex38"
        success = run_example(38, top_code, top_name)
        if success:
            print("EX38 READY!")
'''

target = '        if success:\n            print("EX37 READY!")\n'
if target in c:
    new_c = c.replace(target, target + '\n' + ex38_code)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(new_c)
    print("Ex 38 added successfully to run_ex.py!")
else:
    print("Target not found!")
