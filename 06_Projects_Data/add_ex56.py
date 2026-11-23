import os

path = r'C:\THIS PC\My PC\DSD\run_ex.py'
with open(path, 'r', encoding='utf-8') as f:
    c = f.read()

ex56_code = '''    elif ex_num == 56:
        top_code = """// ============================================================================
//  DE2 top level - Example 56: Dual-Port Block RAM with Enable
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[3:0]   Port A data in dia (displayed on HEX6)
//    SW[8:4]   Port A address addra[4:0] (displayed on HEX5..4)
//    SW[13:9]  Port B address addrb[4:0] (displayed on HEX3..2)
//    SW[17]    write enable wea (displayed on HEX7, 1 = write, 0 = read)
//    HEX1      Port A data out doa
//    HEX0      Port B data out dob
//    CLOCK_50  50MHz system clock
//    LEDR[17:0] SW switches
//    LEDG[0]   wea indicator
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex56 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire ena = 1'b1;
  wire enb = 1'b1;
  wire wea = SW[17];
  wire [4:0] addra = SW[8:4];
  wire [4:0] addrb = SW[13:9];
  wire [3:0] dia = SW[3:0];
  wire [3:0] doa;
  wire [3:0] dob;

  // ---- device under test: behavioral model ----
  dpram_en_behav dut (
    .clk(CLOCK_50),
    .ena(ena),
    .enb(enb),
    .wea(wea),
    .addra(addra),
    .addrb(addrb),
    .dia(dia),
    .doa(doa),
    .dob(dob)
  );

  // ---- outputs ----
  assign LEDR = SW;
  assign LEDG = {8'b0, wea};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({3'b0, wea, dia, 3'b0, addra, 3'b0, addrb, doa, dob}),
    .on(8'b1111_1111),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex56"
        success = run_example(56, top_code, top_name)
        if success:
            print("EX56 READY!")
'''

target = '        if success:\n            print("EX55 READY!")\n'
if target in c and 'ex_num == 56' not in c:
    new_c = c.replace(target, target + '\n' + ex56_code)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(new_c)
    print("Ex 56 added successfully to run_ex.py!")
else:
    print("Ex 56 already present or target not found!")
