import os

path = r'C:\THIS PC\My PC\DSD\run_ex.py'
with open(path, 'r', encoding='utf-8') as f:
    c = f.read()

ex52_code = '''    elif ex_num == 52:
        top_code = """// ============================================================================
//  DE2 top level - Example 52: Block RAM with Enable
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[3:0]   data in di (displayed on HEX6)
//    SW[8:4]   address a[4:0] (displayed on HEX5..4)
//    SW[17]    write enable we (displayed on HEX7, 1 = write, 0 = read)
//    HEX0      data out dout
//    CLOCK_50  50MHz system clock
//    LEDR[17:0] SW switches
//    LEDG[0]   we indicator
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex52 #(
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
  wire we = SW[17];
  wire [4:0] a = SW[8:4];
  wire [3:0] di = SW[3:0];
  wire [3:0] dout;

  // ---- device under test: behavioral model ----
  bram_en_behav dut (
    .clk(CLOCK_50),
    .en(en),
    .we(we),
    .a(a),
    .di(di),
    .dout(dout)
  );

  // ---- outputs ----
  assign LEDR = SW;
  assign LEDG = {8'b0, we};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({3'b0, we, di, 3'b0, a, 12'b0, dout}),
    .on(8'b1111_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex52"
        success = run_example(52, top_code, top_name)
        if success:
            print("EX52 READY!")
'''

target = '        if success:\n            print("EX51 READY!")\n'
if target in c and 'ex_num == 52' not in c:
    new_c = c.replace(target, target + '\n' + ex52_code)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(new_c)
    print("Ex 52 added successfully to run_ex.py!")
else:
    print("Ex 52 already present or target not found!")
