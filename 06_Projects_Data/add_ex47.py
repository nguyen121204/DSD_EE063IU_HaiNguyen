import os

path = r'C:\THIS PC\My PC\DSD\run_ex.py'
with open(path, 'r', encoding='utf-8') as f:
    c = f.read()

ex47_code = '''    elif ex_num == 47:
        top_code = """// ============================================================================
//  DE2 top level - Example 47: 32x4-bit Synchronous RAM (Write-First)
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[3:0]   data in di (displayed on HEX6)
//    SW[8:4]   address addr[4:0] (displayed on HEX5..4)
//    SW[17]    write enable we (displayed on HEX7, 1 = write, 0 = read)
//    HEX0      data out dout
//    CLOCK_50  50MHz system clock
//    LEDR[17:0] SW switches
//    LEDG[0]   we indicator
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex47 #(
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
  wire [4:0] addr = SW[8:4];
  wire [3:0] di = SW[3:0];
  wire [3:0] dout;

  // ---- device under test: behavioral model ----
  ram_wf_behav dut (
    .clk(CLOCK_50),
    .we(we),
    .en(en),
    .addr(addr),
    .di(di),
    .dout(dout)
  );

  // ---- outputs ----
  assign LEDR = SW;
  assign LEDG = {8'b0, we};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({3'b0, we, di, 3'b0, addr, 12'b0, dout}),
    .on(8'b1111_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex47"
        success = run_example(47, top_code, top_name)
        if success:
            print("EX47 READY!")
'''

target = '        if success:\n            print("EX46 READY!")\n'
if target in c and 'ex_num == 47' not in c:
    new_c = c.replace(target, target + '\n' + ex47_code)
    with open(path, 'w', encoding='utf-8') as f:
        f.write(new_c)
    print("Ex 47 added successfully to run_ex.py!")
else:
    print("Ex 47 already present or target not found!")
