import os

path = r'C:\THIS PC\My PC\DSD\run_ex.py'
with open(path, 'r', encoding='utf-8') as f:
    c = f.read()

ex45_code = '''    elif ex_num == 45:
        top_code = """// ============================================================================
//  DE2 top level - Example 45: Resource Sharing (Adder/Subtractor)
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[7:0]   input a (displayed on HEX5..4)
//    SW[11:8]  input b (displayed on HEX6)
//    SW[15:12] input c (displayed on HEX7)
//    SW[17]    oper (0 = a + b, 1 = a - c)
//    HEX1..0   result res (8 bits)
//    LEDR[17:0] SW switches
//    LEDG[0]   oper
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex45 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire [7:0] a = SW[7:0];
  wire [7:0] b = {4'b0, SW[11:8]};
  wire [7:0] c = {4'b0, SW[15:12]};
  wire oper = SW[17];
  wire [7:0] res;

  // ---- device under test: behavioral model ----
  rshare_behav dut (
    .a(a),
    .b(b),
    .c(c),
    .oper(oper),
    .res(res)
  );

  // ---- outputs ----
  assign LEDR = SW;
  assign LEDG = {8'b0, oper};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({SW[15:12], SW[11:8], a, 8'b0, res}),
    .on(8'b1111_0011),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex45"
        success = run_example(45, top_code, top_name)
        if success:
            print("EX45 READY!")
'''

target = '        if success:\n            print("EX44 READY!")\n'
if target in c and 'ex_num == 45' not in c:
    new_c = c.replace(target, target + '\n' + ex45_code)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(new_c)
    print("Ex 45 added successfully to run_ex.py!")
else:
    print("Ex 45 already present or target not found!")
