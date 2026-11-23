import os

path = r'C:\THIS PC\My PC\DSD\run_ex.py'
with open(path, 'r', encoding='utf-8') as f:
    c = f.read()

ex58_code = '''    elif ex_num == 58:
        top_code = """// ============================================================================
//  DE2 top level - Example 58: ROM with Registered Address
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[3:0]   address addr[3:0] (displayed on HEX5..4)
//    HEX0      data out
//    CLOCK_50  50MHz system clock
//    LEDR[3:0] addr bits
//    LEDG[3:0] data bits
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex58 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire en = 1'b1;
  wire [4:0] addr = {1'b0, SW[3:0]};
  wire [3:0] data;

  // ---- device under test: behavioral model ----
  rom_ra_behav dut (
    .clk(CLOCK_50),
    .en(en),
    .addr(addr),
    .data(data)
  );

  // ---- outputs ----
  assign LEDR = SW;
  assign LEDG = {5'b0, data};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({8'b0, 3'b0, addr, 8'b0, 4'b0, data}),
    .on(8'b0011_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex58"
        success = run_example(58, top_code, top_name)
        if success:
            print("EX58 READY!")
'''

target = '        if success:\n            print("EX57 READY!")\n'
if target in c and 'ex_num == 58' not in c:
    new_c = c.replace(target, target + '\n' + ex58_code)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(new_c)
    print("Ex 58 added successfully to run_ex.py!")
else:
    print("Ex 58 already present or target not found!")
