import os
import sys
import csv
import subprocess

def run_example(ex_num, top_v_content, top_module_name):
    base_dir = r"C:\THIS PC\My PC\DSD"
    build_dir = rf"C:\DSD_build\ex{ex_num:02d}"
    os.makedirs(build_dir, exist_ok=True)
    
    # Locate student ex folder
    target_folder_name = f"HW5_ex{ex_num:02d}_NguyenHongHaiNguyen_EEEEIU22093"
    student_ex_dir = os.path.join(base_dir, target_folder_name)
    os.makedirs(student_ex_dir, exist_ok=True)
    
    # 1. Write de2_top_exNN.v
    top_file_name = f"{top_module_name}.v"
    with open(os.path.join(build_dir, top_file_name), 'w', encoding='utf-8') as f:
        f.write(top_v_content)
    with open(os.path.join(student_ex_dir, top_file_name), 'w', encoding='utf-8') as f:
        f.write(top_v_content)
        
    # 2. Copy design.sv and de2_lib.v
    design_src = os.path.join(student_ex_dir, "design.sv")
    if not os.path.exists(design_src):
        # Fallback search
        for d in os.listdir(base_dir):
            if d.startswith(f"HW5_ex{ex_num:02d}"):
                cand = os.path.join(base_dir, d, "design.sv")
                if os.path.exists(cand):
                    design_src = cand
                    break
                    
    with open(design_src, 'r', encoding='utf-8', errors='ignore') as f:
        des_code = f.read()
    with open(os.path.join(build_dir, "design.sv"), 'w', encoding='utf-8') as f:
        f.write(des_code)
        
    de2_lib_src = os.path.join(base_dir, "de2_lib.v")
    with open(de2_lib_src, 'r', encoding='utf-8') as f:
        lib_code = f.read()
    with open(os.path.join(build_dir, "de2_lib.v"), 'w', encoding='utf-8') as f:
        f.write(lib_code)
    with open(os.path.join(student_ex_dir, "de2_lib.v"), 'w', encoding='utf-8') as f:
        f.write(lib_code)
        
    # 3. Generate QSF
    csv_path = os.path.join(base_dir, "DE2_115_pin_assignments.csv")
    pins = {}
    with open(csv_path, 'r', encoding='utf-8', errors='ignore') as f:
        for row in csv.reader(f):
            if len(row) >= 3 and row[2].startswith('PIN_'):
                pins[row[0]] = row[2]

    qsf_lines = [
        'set_global_assignment -name FAMILY "Cyclone IV E"',
        'set_global_assignment -name DEVICE EP4CE115F29C7',
        f'set_global_assignment -name TOP_LEVEL_ENTITY {top_module_name}',
        'set_global_assignment -name PROJECT_OUTPUT_DIRECTORY output_files',
        'set_global_assignment -name VERILOG_FILE design.sv',
        'set_global_assignment -name VERILOG_FILE de2_lib.v',
        f'set_global_assignment -name VERILOG_FILE {top_file_name}'
    ]

    needed = ['CLOCK_50']
    for i in range(4): needed.append(f'KEY[{i}]')
    for i in range(18): needed.append(f'SW[{i}]')
    for i in range(18): needed.append(f'LEDR[{i}]')
    for i in range(9): needed.append(f'LEDG[{i}]')
    for h in range(8):
        for s in range(7):
            needed.append(f'HEX{h}[{s}]')

    for name in needed:
        p = pins.get(name)
        if p:
            qsf_lines.append(f'set_location_assignment {p} -to {name}')

    rev_name = f"hw5_ex{ex_num:02d}"
    qsf_path = os.path.join(build_dir, f"{rev_name}.qsf")
    with open(qsf_path, 'w', encoding='utf-8') as out:
        out.write('\n'.join(qsf_lines) + '\n')
    with open(os.path.join(student_ex_dir, f"{rev_name}.qsf"), 'w', encoding='utf-8') as out:
        out.write('\n'.join(qsf_lines) + '\n')

    with open(os.path.join(build_dir, f"{rev_name}.qpf"), 'w', encoding='utf-8') as out:
        out.write(f'PROJECT_REVISION = "{rev_name}"\n')
    with open(os.path.join(student_ex_dir, f"{rev_name}.qpf"), 'w', encoding='utf-8') as out:
        out.write(f'PROJECT_REVISION = "{rev_name}"\n')

    # 4. Compile
    quartus_sh = r"C:\intelFPGA_lite\20.1\quartus\bin64\quartus_sh.exe"
    print(f"Compiling {rev_name} with Quartus Prime...")
    cmd_compile = [quartus_sh, "--flow", "compile", rev_name]
    res_c = subprocess.run(cmd_compile, cwd=build_dir, capture_output=True, text=True)
    if res_c.returncode != 0:
        print("Compile ERROR:")
        print(res_c.stderr)
        print(res_c.stdout[-1000:])
        return False
    print("Compilation SUCCESS!")

    # 5. Program
    sof_path = os.path.join(build_dir, "output_files", f"{rev_name}.sof")
    quartus_pgm = r"C:\intelFPGA_lite\20.1\quartus\bin64\quartus_pgm.exe"
    print(f"Programming {sof_path} to DE2-115 via USB-Blaster...")
    cmd_pgm = [quartus_pgm, "-c", "USB-Blaster [USB-0]", "-m", "JTAG", "-o", f"p;{sof_path}@1"]
    res_p = subprocess.run(cmd_pgm, capture_output=True, text=True)
    if res_p.returncode != 0:
        print("Programming ERROR:")
        print(res_p.stderr)
        print(res_p.stdout)
        return False
    print("Programming SUCCESS! Bitstream live on DE2-115.")
    
    # Copy build artifacts back to student dir
    out_dir_src = os.path.join(build_dir, "output_files")
    out_dir_dst = os.path.join(student_ex_dir, "output_files")
    os.makedirs(out_dir_dst, exist_ok=True)
    for f in os.listdir(out_dir_src):
        src_f = os.path.join(out_dir_src, f)
        dst_f = os.path.join(out_dir_dst, f)
        if os.path.isfile(src_f):
            with open(src_f, 'rb') as fp_in, open(dst_f, 'wb') as fp_out:
                fp_out.write(fp_in.read())
    return True

if __name__ == "__main__":
    ex_num = int(sys.argv[1])
    if ex_num == 2:
        top_code = """// ============================================================================
//  DE2 top level - Example 2: D Flip-Flop with Positive-Edge Clock and Clock Enable
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[0]   d input
//    SW[1]   ce (clock enable)
//    KEY[0]  clk (manual clock: press = rising edge)
//    KEY[3]  hold to show student ID on HEX7..HEX0
//    LEDR[0] q output
//    LEDG[8] clock indicator
//    LEDG[0] ce indicator
// ============================================================================
module de2_top_ex02 #(
  parameter AUTO_CLOCK = 0,
  parameter integer DIV = 25_000_000,
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire clk;
  wire d  = SW[0];
  wire ce = SW[1];
  wire q;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  flop_ce_behav dut (
    .clk(clk),
    .d(d),
    .ce(ce),
    .q(q)
  );

  // ---- outputs ----
  assign LEDR = {17'b0, q};
  assign LEDG = {clk, 7'b0, ce};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({28'b0, 3'b0, q}),
    .on(8'b0000_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex02"
        success = run_example(2, top_code, top_name)
        if success:
            print("EX02 READY!")
    elif ex_num == 3:
        top_code = """// ============================================================================
//  DE2 top level - Example 3: 4-bit Register with Positive-Edge Clock, Asynchronous Set and Clock Enable
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[3:0]   d (4-bit data input)
//    SW[4]     ce (clock enable)
//    KEY[1]    pre (asynchronous preset: pressed = 1)
//    KEY[0]    clk (manual clock: press = rising edge)
//    KEY[3]    hold to show student ID on HEX7..HEX0
//    LEDR[3:0] q output (4 bits)
//    HEX0      q output (hex digit 0..F)
//    LEDG[8]   clock indicator
//    LEDG[0]   ce indicator
// ============================================================================
module de2_top_ex03 #(
  parameter AUTO_CLOCK = 0,
  parameter integer DIV = 25_000_000,
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire clk;
  wire [3:0] d = SW[3:0];
  wire ce = SW[4];
  wire pre = ~KEY[1];
  wire [3:0] q;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  reg4_aset_ce_behav dut (
    .clk(clk),
    .d(d),
    .ce(ce),
    .pre(pre),
    .q(q)
  );

  // ---- outputs ----
  assign LEDR = {14'b0, q};
  assign LEDG = {clk, 7'b0, ce};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({28'b0, q}),
    .on(8'b0000_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex03"
        success = run_example(3, top_code, top_name)
        if success:
            print("EX03 READY!")
    elif ex_num == 4:
        top_code = """// ============================================================================
//  DE2 top level - Example 4: D Latch with Positive Gate
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[0]   d (data input)
//    SW[1]   g (positive gate enable: 1 -> transparent, 0 -> hold)
//    KEY[3]  hold to show student ID on HEX7..HEX0
//    LEDR[0] q output
//    LEDG[0] g indicator
// ============================================================================
module de2_top_ex04 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire d = SW[0];
  wire g = SW[1];
  wire q;

  // ---- device under test: behavioral model ----
  latch_p_behav dut (
    .g(g),
    .d(d),
    .q(q)
  );

  // ---- outputs ----
  assign LEDR = {17'b0, q};
  assign LEDG = {8'b0, g};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({28'b0, 3'b0, q}),
    .on(8'b0000_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex04"
        success = run_example(4, top_code, top_name)
        if success:
            print("EX04 READY!")
    elif ex_num == 5:
        top_code = """// ============================================================================
//  DE2 top level - Example 5: D Latch with Positive Gate and Asynchronous Clear
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[0]   d (data input)
//    SW[1]   g (positive gate enable: 1 -> transparent)
//    SW[2]   clr (asynchronous clear: 1 -> force q=0)
//    KEY[3]  hold to show student ID on HEX7..HEX0
//    LEDR[0] q output
//    LEDG[0] g indicator
//    LEDG[1] clr indicator
// ============================================================================
module de2_top_ex05 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire d   = SW[0];
  wire g   = SW[1];
  wire clr = SW[2];
  wire q;

  // ---- device under test: behavioral model ----
  latch_clr_behav dut (
    .g(g),
    .d(d),
    .clr(clr),
    .q(q)
  );

  // ---- outputs ----
  assign LEDR = {17'b0, q};
  assign LEDG = {7'b0, clr, g};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({28'b0, 3'b0, q}),
    .on(8'b0000_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex05"
        success = run_example(5, top_code, top_name)
        if success:
            print("EX05 READY!")
    elif ex_num == 6:
        top_code = """// ============================================================================
//  DE2 top level - Example 6: 4-bit Latch with Inverted Gate and Asynchronous Preset
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[3:0]   d (4-bit data input)
//    SW[4]     g (inverted gate: 0 -> transparent, 1 -> hold)
//    SW[5]     pre (asynchronous preset: 1 -> force q=4'b1111)
//    KEY[3]    hold to show student ID on HEX7..HEX0
//    LEDR[3:0] q output (4 bits)
//    HEX0      q output (0..F)
//    LEDG[0]   transparent indicator (~g)
//    LEDG[1]   pre indicator
// ============================================================================
module de2_top_ex06 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire [3:0] d   = SW[3:0];
  wire       g   = SW[4];
  wire       pre = SW[5];
  wire [3:0] q;

  // ---- device under test: behavioral model ----
  latch4_ng_pre_behav dut (
    .g(g),
    .d(d),
    .pre(pre),
    .q(q)
  );

  // ---- outputs ----
  assign LEDR = {14'b0, q};
  assign LEDG = {7'b0, pre, ~g};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({28'b0, q}),
    .on(8'b0000_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex06"
        success = run_example(6, top_code, top_name)
        if success:
            print("EX06 READY!")
    elif ex_num == 7:
        top_code = """// ============================================================================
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
"""
        top_name = "de2_top_ex07"
        success = run_example(7, top_code, top_name)
        if success:
            print("EX07 READY!")
    elif ex_num == 8:
        top_code = """// ============================================================================
//  DE2 top level - Example 8: Tri-State Element Using a Concurrent Assignment
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[0]    ia (Driver A input)
//    SW[1]    ta (Driver A tri-state: 0 = enable, 1 = high-Z)
//    SW[2]    ib (Driver B input)
//    SW[3]    tb (Driver B tri-state: 0 = enable, 1 = high-Z)
//    KEY[3]   hold to show student ID on HEX7..HEX0
//    LEDR[0]  bus resolved output
//    LEDG[0]  A enabled indicator (~ta)
//    LEDG[1]  B enabled indicator (~tb)
//    LEDR[17] contention warning (~ta & ~tb & (ia != ib))
// ============================================================================
module de2_top_ex08 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire ia = SW[0];
  wire ta = SW[1];
  wire ib = SW[2];
  wire tb = SW[3];

  wire en_a = ~ta;
  wire en_b = ~tb;

  wire contention = en_a & en_b & (ia != ib);

  wire bus_val = contention ? 1'b0 :
                 en_a       ? ia   :
                 en_b       ? ib   : 1'b0;

  assign LEDR = {contention, 16'b0, bus_val};
  assign LEDG = {7'b0, en_b, en_a};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({28'b0, 3'b0, bus_val}),
    .on(8'b0000_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex08"
        success = run_example(8, top_code, top_name)
        if success:
            print("EX08 READY!")
    elif ex_num == 9:
        top_code = """// ============================================================================
//  DE2 top level - Example 9: 4-bit unsigned up counter with asynchronous clear
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    KEY[0]  manual clock (press = one count up)
//    KEY[1]  clr (press to clear to 0)
//    KEY[3]  hold to show student ID on HEX7..HEX0
//    HEX0    counter value (0..F)
//    LEDR[3:0] counter bits
//    LEDG[8] clock indicator
//    LEDG[0] clr active indicator
// ============================================================================
module de2_top_ex09 #(
  parameter AUTO_CLOCK = 0,
  parameter integer DIV = 25_000_000,
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire clk;
  wire clr = ~KEY[1];
  wire [3:0] q;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  cnt_up_aclr_behav dut (
    .clk(clk),
    .clr(clr),
    .q(q)
  );

  // ---- outputs ----
  assign LEDR = {14'b0, q};
  assign LEDG = {clk, 7'b0, clr};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({28'b0, q}),
    .on(8'b0000_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex09"
        success = run_example(9, top_code, top_name)
        if success:
            print("EX09 READY!")
    elif ex_num == 10:
        top_code = """// ============================================================================
//  DE2 top level - Example 10: 4-bit Unsigned Down Counter with Synchronous Set
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    KEY[0]  clk (manual clock: press = one count down)
//    SW[0]   s (synchronous set: when up, clock sets counter to F)
//    KEY[3]  hold to show student ID on HEX7..HEX0
//    HEX0    counter value (0..F)
//    LEDR[3:0] counter bits
//    LEDG[8] clock indicator
//    LEDG[0] s indicator
// ============================================================================
module de2_top_ex10 #(
  parameter AUTO_CLOCK = 0,
  parameter integer DIV = 25_000_000,
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire clk;
  wire s = SW[0];
  wire [3:0] q;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  cnt_dn_sset_behav dut (
    .clk(clk),
    .s(s),
    .q(q)
  );

  // ---- outputs ----
  assign LEDR = {14'b0, q};
  assign LEDG = {clk, 7'b0, s};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({28'b0, q}),
    .on(8'b0000_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex10"
        success = run_example(10, top_code, top_name)
        if success:
            print("EX10 READY!")
    elif ex_num == 11:
        top_code = """// ============================================================================
//  DE2 top level - Example 11: 4-bit Unsigned Up Counter with Asynchronous Load
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    KEY[0]  clk (manual clock: press = one count up)
//    KEY[1]  load (hold to asynchronously load SW[3:0] into counter)
//    SW[3:0] d (4-bit data to load)
//    KEY[3]  hold to show student ID on HEX7..HEX0
//    HEX0    counter value q (0..F)
//    HEX4    load input value d (0..F)
//    LEDR[3:0] counter bits q
//    LEDG[8] clock indicator
//    LEDG[1] load indicator
// ============================================================================
module de2_top_ex11 #(
  parameter AUTO_CLOCK = 0,
  parameter integer DIV = 25_000_000,
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire clk;
  wire load = ~KEY[1];
  wire [3:0] d = SW[3:0];
  wire [3:0] q;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  cnt_aload_behav dut (
    .clk(clk),
    .load(load),
    .d(d),
    .q(q)
  );

  // ---- outputs ----
  assign LEDR = {14'b0, q};
  assign LEDG = {clk, 6'b0, load, 1'b0};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({12'b0, d, 12'b0, q}),
    .on(8'b0001_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex11"
        success = run_example(11, top_code, top_name)
        if success:
            print("EX11 READY!")
    elif ex_num == 12:
        top_code = """// ============================================================================
//  DE2 top level - Example 12: 4-bit Unsigned Up Counter with Synchronous Load of a Constant
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    KEY[0]  clk (manual clock: press = one count up)
//    SW[0]   sload (synchronous load: when up, clock loads constant 4'b1010 = A)
//    KEY[3]  hold to show student ID on HEX7..HEX0
//    HEX0    counter value q (0..F)
//    LEDR[3:0] counter bits q
//    LEDG[8] clock indicator
//    LEDG[0] sload indicator
// ============================================================================
module de2_top_ex12 #(
  parameter AUTO_CLOCK = 0,
  parameter integer DIV = 25_000_000,
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire clk;
  wire sload = SW[0];
  wire [3:0] q;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  cnt_sload_behav dut (
    .clk(clk),
    .sload(sload),
    .q(q)
  );

  // ---- outputs ----
  assign LEDR = {14'b0, q};
  assign LEDG = {clk, 7'b0, sload};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({28'b0, q}),
    .on(8'b0000_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex12"
        success = run_example(12, top_code, top_name)
        if success:
            print("EX12 READY!")
    elif ex_num == 13:
        top_code = """// ============================================================================
//  DE2 top level - Example 13: 4-bit Unsigned Up Counter with Asynchronous Clear and Clock Enable
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    KEY[0]  clk (manual clock: press = one count up)
//    KEY[1]  clr (press to asynchronously clear counter to 0)
//    SW[0]   ce (clock enable: 1 = count, 0 = freeze)
//    KEY[3]  hold to show student ID on HEX7..HEX0
//    HEX0    counter value q (0..F)
//    LEDR[3:0] counter bits q
//    LEDG[8] clock indicator
//    LEDG[0] ce indicator
// ============================================================================
module de2_top_ex13 #(
  parameter AUTO_CLOCK = 0,
  parameter integer DIV = 25_000_000,
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire clk;
  wire clr = ~KEY[1];
  wire ce  = SW[0];
  wire [3:0] q;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  cnt_aclr_ce_behav dut (
    .clk(clk),
    .clr(clr),
    .ce(ce),
    .q(q)
  );

  // ---- outputs ----
  assign LEDR = {14'b0, q};
  assign LEDG = {clk, 7'b0, ce};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({28'b0, q}),
    .on(8'b0000_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex13"
        success = run_example(13, top_code, top_name)
        if success:
            print("EX13 READY!")
    elif ex_num == 14:
        top_code = """// ============================================================================
//  DE2 top level - Example 14: 4-bit Unsigned Up/Down Counter with Asynchronous Clear
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    KEY[0]  clk (manual clock: press = one step)
//    KEY[1]  clr (press to asynchronously clear counter to 0)
//    SW[0]   up_down (direction: 1 = UP, 0 = DOWN)
//    KEY[3]  hold to show student ID on HEX7..HEX0
//    HEX0    counter value q (0..F)
//    LEDR[3:0] counter bits q
//    LEDG[8] clock indicator
//    LEDG[0] up_down indicator (1 = UP)
// ============================================================================
module de2_top_ex14 #(
  parameter AUTO_CLOCK = 0,
  parameter integer DIV = 25_000_000,
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire clk;
  wire clr = ~KEY[1];
  wire up_down = SW[0];
  wire [3:0] q;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  cnt_updn_behav dut (
    .clk(clk),
    .clr(clr),
    .up_down(up_down),
    .q(q)
  );

  // ---- outputs ----
  assign LEDR = {14'b0, q};
  assign LEDG = {clk, 7'b0, up_down};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({28'b0, q}),
    .on(8'b0000_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex14"
        success = run_example(14, top_code, top_name)
        if success:
            print("EX14 READY!")
    elif ex_num == 15:
        top_code = """// ============================================================================
//  DE2 top level - Example 15: 4-bit Signed Up Counter with Asynchronous Reset
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    KEY[0]  clk (manual clock: press = one count up)
//    KEY[1]  clr (press to asynchronously clear counter to 0)
//    KEY[3]  hold to show student ID on HEX7..HEX0
//    HEX0    magnitude |q| (0..8)
//    LEDG[0] sign indicator (1 = negative)
//    LEDR[3:0] raw 2's complement counter bits q
//    LEDG[8] clock indicator
// ============================================================================
module de2_top_ex15 #(
  parameter AUTO_CLOCK = 0,
  parameter integer DIV = 25_000_000,
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire clk;
  wire clr = ~KEY[1];
  wire signed [3:0] q;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  cnt_signed_behav dut (
    .clk(clk),
    .clr(clr),
    .q(q)
  );

  wire sign = q[3];
  wire [3:0] mag = sign ? (-q) : q;

  // ---- outputs ----
  assign LEDR = {14'b0, q};
  assign LEDG = {clk, 7'b0, sign};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({28'b0, mag}),
    .on(8'b0000_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex15"
        success = run_example(15, top_code, top_name)
        if success:
            print("EX15 READY!")

    elif ex_num == 16:
        top_code = """// ============================================================================
//  DE2 top level - Example 16: 4-bit Up Counter with Modulo Maximum (Mod-10)
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    KEY[0]  clk (manual clock: press = one count up)
//    KEY[1]  clr (press to asynchronously clear counter to 0)
//    KEY[3]  hold to show student ID on HEX7..HEX0
//    HEX0    counter output q (0..9, rolls over at 10)
//    HEX4    modulo limit MAX (displays 'A' for 10)
//    LEDR[3:0] counter bits q
//    LEDG[0] clock indicator
//    LEDG[1] clr indicator
// ============================================================================
module de2_top_ex16 #(
  parameter AUTO_CLOCK = 0,
  parameter integer DIV = 25_000_000,
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire clk;
  wire clr = ~KEY[1];
  wire [3:0] q;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model with MAX=10 ----
  cnt_mod_behav #(.MAX_SQRT(4), .MAX(10)) dut (
    .clk(clk),
    .clr(clr),
    .q(q)
  );

  // ---- outputs ----
  assign LEDR = {14'b0, q};
  assign LEDG = {clk, 6'b0, clr, clk};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({12'b0, 4'hA, 12'b0, q}),
    .on(8'b0001_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex16"
        success = run_example(16, top_code, top_name)
        if success:
            print("EX16 READY!")

    elif ex_num == 17:
        top_code = """// ============================================================================
//  DE2 top level - Example 17: 4-bit Up Accumulator with Asynchronous Clear
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    KEY[0]  clk (manual clock: press = add SW[3:0] into accumulator)
//    KEY[1]  clr (press to asynchronously clear accumulator to 0)
//    KEY[3]  hold to show student ID on HEX7..HEX0
//    SW[3:0] input increment d (displayed on HEX4)
//    HEX0    accumulator total q
//    LEDR[3:0] accumulator bits q
//    LEDR[17:14] input d (SW[3:0])
//    LEDG[0] clock indicator
//    LEDG[1] clr indicator
// ============================================================================
module de2_top_ex17 #(
  parameter AUTO_CLOCK = 0,
  parameter integer DIV = 25_000_000,
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire clk;
  wire clr = ~KEY[1];
  wire [3:0] d = SW[3:0];
  wire [3:0] q;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  accum_behav dut (
    .clk(clk),
    .clr(clr),
    .d(d),
    .q(q)
  );

  // ---- outputs ----
  assign LEDR = {d, 10'b0, q};
  assign LEDG = {clk, 6'b0, clr, clk};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({12'b0, d, 12'b0, q}),
    .on(8'b0001_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex17"
        success = run_example(17, top_code, top_name)
        if success:
            print("EX17 READY!")

    elif ex_num == 18:
        top_code = """// ============================================================================
//  DE2 top level - Example 18: 8-bit Shift Register (SISO)
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    KEY[0]    clk (manual clock: press = shift one bit in)
//    KEY[3]    hold to show student ID on HEX7..HEX0
//    SW[0]     serial input bit si (0 or 1)
//    HEX4      serial input bit si (0 or 1)
//    HEX1..0   8-bit shift register content in hex
//    LEDR[7:0] 8-bit shift register content bits
//    LEDR[17]  serial output bit so
//    LEDG[0]   serial input si indicator
//    LEDG[8]   clock indicator
// ============================================================================
module de2_top_ex18 #(
  parameter AUTO_CLOCK = 0,
  parameter integer DIV = 25_000_000,
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire clk;
  wire si = SW[0];
  wire so;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  sh_siso_behav dut (
    .clk(clk),
    .si(si),
    .so(so)
  );

  // Mirror internal state to show full 8-bit shift on LEDs/HEX
  reg [7:0] shift_reg = 8'b0;
  always @(posedge clk) begin
    shift_reg <= {shift_reg[6:0], si};
  end

  // ---- outputs ----
  assign LEDR = {so, 9'b0, shift_reg};
  assign LEDG = {clk, 7'b0, si};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({12'b0, 3'b0, si, 8'b0, shift_reg}),
    .on(8'b0001_0011),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex18"
        success = run_example(18, top_code, top_name)
        if success:
            print("EX18 READY!")

    elif ex_num == 19:
        top_code = """// ============================================================================
//  DE2 top level - Example 19: 8-bit Shift Register Neg-Edge CE (SISO)
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    KEY[0]    clk (manual clock: press/release = shift on negedge)
//    KEY[3]    hold to show student ID on HEX7..HEX0
//    SW[0]     serial input bit si (0 or 1)
//    SW[1]     clock enable ce (1 = enable shift, 0 = freeze)
//    HEX5      ce (0 or 1)
//    HEX4      si (0 or 1)
//    HEX1..0   8-bit shift register content in hex
//    LEDR[7:0] 8-bit shift register content bits
//    LEDR[17]  serial output bit so
//    LEDG[0]   si indicator
//    LEDG[1]   ce indicator
//    LEDG[8]   clock indicator
// ============================================================================
module de2_top_ex19 #(
  parameter AUTO_CLOCK = 0,
  parameter integer DIV = 25_000_000,
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire clk;
  wire si = SW[0];
  wire ce = SW[1];
  wire so;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  sh_neg_ce_behav dut (
    .clk(clk),
    .ce(ce),
    .si(si),
    .so(so)
  );

  // Mirror internal state
  reg [7:0] shift_reg = 8'b0;
  always @(negedge clk) begin
    if (ce)
      shift_reg <= {shift_reg[6:0], si};
  end

  // ---- outputs ----
  assign LEDR = {so, 9'b0, shift_reg};
  assign LEDG = {clk, 6'b0, ce, si};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({8'b0, 3'b0, ce, 3'b0, si, 8'b0, shift_reg}),
    .on(8'b0011_0011),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex19"
        success = run_example(19, top_code, top_name)
        if success:
            print("EX19 READY!")

    elif ex_num == 20:
        top_code = """// ============================================================================
//  DE2 top level - Example 20: 8-bit Shift Register with Asynchronous Clear
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    KEY[0]    clk (manual clock: press = shift one bit in)
//    KEY[1]    clr (press to asynchronously clear shift register to 0)
//    KEY[3]    hold to show student ID on HEX7..HEX0
//    SW[0]     serial input bit si (0 or 1)
//    HEX4      si (0 or 1)
//    HEX1..0   8-bit shift register content in hex
//    LEDR[7:0] 8-bit shift register content bits
//    LEDR[17]  serial output bit so
//    LEDG[0]   si indicator
//    LEDG[1]   clr indicator
//    LEDG[8]   clock indicator
// ============================================================================
module de2_top_ex20 #(
  parameter AUTO_CLOCK = 0,
  parameter integer DIV = 25_000_000,
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire clk;
  wire clr = ~KEY[1];
  wire si = SW[0];
  wire so;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  sh_aclr_behav dut (
    .clk(clk),
    .clr(clr),
    .si(si),
    .so(so)
  );

  // Mirror internal state
  reg [7:0] shift_reg = 8'b0;
  always @(posedge clk or posedge clr) begin
    if (clr)
      shift_reg <= 8'b0;
    else
      shift_reg <= {shift_reg[6:0], si};
  end

  // ---- outputs ----
  assign LEDR = {so, 9'b0, shift_reg};
  assign LEDG = {clk, 6'b0, clr, si};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({12'b0, 3'b0, si, 8'b0, shift_reg}),
    .on(8'b0001_0011),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex20"
        success = run_example(20, top_code, top_name)
        if success:
            print("EX20 READY!")

    elif ex_num == 21:
        top_code = """// ============================================================================
//  DE2 top level - Example 21: 8-bit Shift Register with Synchronous Set
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    KEY[0]    clk (manual clock: press = shift one bit in or sync set)
//    KEY[3]    hold to show student ID on HEX7..HEX0
//    SW[0]     serial input bit si (0 or 1)
//    SW[1]     sync set bit s (1 = set all to 1s on clk edge)
//    HEX5      s (0 or 1)
//    HEX4      si (0 or 1)
//    HEX1..0   8-bit shift register content in hex
//    LEDR[7:0] 8-bit shift register content bits
//    LEDR[17]  serial output bit so
//    LEDG[0]   si indicator
//    LEDG[1]   s indicator
//    LEDG[8]   clock indicator
// ============================================================================
module de2_top_ex21 #(
  parameter AUTO_CLOCK = 0,
  parameter integer DIV = 25_000_000,
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire clk;
  wire si = SW[0];
  wire s  = SW[1];
  wire so;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  sh_sset_behav dut (
    .clk(clk),
    .s(s),
    .si(si),
    .so(so)
  );

  // Mirror internal state
  reg [7:0] shift_reg = 8'b0;
  always @(posedge clk) begin
    if (s)
      shift_reg <= 8'b11111111;
    else
      shift_reg <= {shift_reg[6:0], si};
  end

  // ---- outputs ----
  assign LEDR = {so, 9'b0, shift_reg};
  assign LEDG = {clk, 6'b0, s, si};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({8'b0, 3'b0, s, 3'b0, si, 8'b0, shift_reg}),
    .on(8'b0011_0011),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex21"
        success = run_example(21, top_code, top_name)
        if success:
            print("EX21 READY!")

    elif ex_num == 22:
        top_code = """// ============================================================================
//  DE2 top level - Example 22: 8-bit Shift Register (SIPO)
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    KEY[0]    clk (manual clock: press = shift one bit in)
//    KEY[3]    hold to show student ID on HEX7..HEX0
//    SW[0]     serial input bit si (0 or 1)
//    HEX4      si (0 or 1)
//    HEX1..0   parallel output po in hex
//    LEDR[7:0] parallel output po bits
//    LEDG[0]   si indicator
//    LEDG[8]   clock indicator
// ============================================================================
module de2_top_ex22 #(
  parameter AUTO_CLOCK = 0,
  parameter integer DIV = 25_000_000,
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire clk;
  wire si = SW[0];
  wire [7:0] po;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  sh_sipo_behav dut (
    .clk(clk),
    .si(si),
    .po(po)
  );

  // ---- outputs ----
  assign LEDR = {10'b0, po};
  assign LEDG = {clk, 7'b0, si};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({12'b0, 3'b0, si, 8'b0, po}),
    .on(8'b0001_0011),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex22"
        success = run_example(22, top_code, top_name)
        if success:
            print("EX22 READY!")

    elif ex_num == 23:
        top_code = """// ============================================================================
//  DE2 top level - Example 23: 8-bit Shift Register with Asynchronous Load (PISO)
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    KEY[0]    clk (manual clock: press = shift one bit)
//    KEY[1]    load (press = asynchronously load parallel data SW[7:0])
//    KEY[3]    hold to show student ID on HEX7..HEX0
//    SW[7:0]   parallel load data d (displayed on HEX5..HEX4)
//    SW[8]     serial input bit si
//    HEX5..4   parallel input data d in hex
//    HEX1..0   shift register contents in hex
//    LEDR[7:0] shift register bits
//    LEDR[17]  serial output bit so
//    LEDG[0]   load indicator
//    LEDG[8]   clock indicator
// ============================================================================
module de2_top_ex23 #(
  parameter AUTO_CLOCK = 0,
  parameter integer DIV = 25_000_000,
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire clk;
  wire load = ~KEY[1];
  wire si   = SW[8];
  wire [7:0] d = SW[7:0];
  wire so;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  sh_aload_behav dut (
    .clk(clk),
    .load(load),
    .si(si),
    .d(d),
    .so(so)
  );

  // Mirror internal state
  reg [7:0] shift_reg = 8'b0;
  always @(posedge clk or posedge load) begin
    if (load)
      shift_reg <= d;
    else
      shift_reg <= {shift_reg[6:0], si};
  end

  // ---- outputs ----
  assign LEDR = {so, 9'b0, shift_reg};
  assign LEDG = {clk, 6'b0, load, clk};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({8'b0, d, 8'b0, shift_reg}),
    .on(8'b0011_0011),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex23"
        success = run_example(23, top_code, top_name)
        if success:
            print("EX23 READY!")

    elif ex_num == 24:
        top_code = """// ============================================================================
//  DE2 top level - Example 24: 8-bit Shift Register with Synchronous Load (PISO)
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    KEY[0]    clk (manual clock: press = shift or sync load)
//    KEY[1]    sload (hold/press = synchronously load parallel data SW[7:0] on clk)
//    KEY[3]    hold to show student ID on HEX7..HEX0
//    SW[7:0]   parallel load data d (displayed on HEX5..HEX4)
//    SW[8]     serial input bit si
//    HEX5..4   parallel input data d in hex
//    HEX1..0   shift register contents in hex
//    LEDR[7:0] shift register bits
//    LEDR[17]  serial output bit so
//    LEDG[0]   sload indicator
//    LEDG[8]   clock indicator
// ============================================================================
module de2_top_ex24 #(
  parameter AUTO_CLOCK = 0,
  parameter integer DIV = 25_000_000,
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire clk;
  wire sload = ~KEY[1];
  wire si    = SW[8];
  wire [7:0] d = SW[7:0];
  wire so;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  sh_sload_behav dut (
    .clk(clk),
    .sload(sload),
    .si(si),
    .d(d),
    .so(so)
  );

  // Mirror internal state
  reg [7:0] shift_reg = 8'b0;
  always @(posedge clk) begin
    if (sload)
      shift_reg <= d;
    else
      shift_reg <= {shift_reg[6:0], si};
  end

  // ---- outputs ----
  assign LEDR = {so, 9'b0, shift_reg};
  assign LEDG = {clk, 6'b0, sload, clk};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({8'b0, d, 8'b0, shift_reg}),
    .on(8'b0011_0011),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex24"
        success = run_example(24, top_code, top_name)
        if success:
            print("EX24 READY!")

    elif ex_num == 25:
        top_code = """// ============================================================================
//  DE2 top level - Example 25: 8-bit Shift Register Left/Right (Bidirectional)
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    KEY[0]    clk (manual clock: press = shift one bit)
//    KEY[3]    hold to show student ID on HEX7..HEX0
//    SW[0]     serial input bit si
//    SW[1]     direction left_right (0 = Shift Left, 1 = Shift Right)
//    HEX5      direction left_right (0 or 1)
//    HEX4      serial input bit si (0 or 1)
//    HEX1..0   shift register output po in hex
//    LEDR[7:0] shift register bits
//    LEDG[0]   si indicator
//    LEDG[1]   left_right indicator
//    LEDG[8]   clock indicator
// ============================================================================
module de2_top_ex25 #(
  parameter AUTO_CLOCK = 0,
  parameter integer DIV = 25_000_000,
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire clk;
  wire si         = SW[0];
  wire left_right = SW[1];
  wire [7:0] po;

  clock_source #(.AUTO(AUTO_CLOCK), .DIV(DIV)) u_clk (
    .CLOCK_50(CLOCK_50),
    .key0_n(KEY[0]),
    .clk(clk)
  );

  // ---- device under test: behavioral model ----
  sh_lr_behav dut (
    .clk(clk),
    .si(si),
    .left_right(left_right),
    .po(po)
  );

  // ---- outputs ----
  assign LEDR = {10'b0, po};
  assign LEDG = {clk, 6'b0, left_right, si};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({8'b0, 3'b0, left_right, 3'b0, si, 8'b0, po}),
    .on(8'b0011_0011),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex25"
        success = run_example(25, top_code, top_name)
        if success:
            print("EX25 READY!")

    elif ex_num == 26:
        top_code = """// ============================================================================
//  DE2 top level - Example 26: 4-to-1 Multiplexer using if-else
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[3:0]   data inputs a, b, c, d
//    SW[17:16] select inputs s[1:0]
//    HEX4      select lines s[1:0] (displays 0..3)
//    HEX0      multiplexer output o (0 or 1)
//    LEDR[3:0] data inputs a, b, c, d
//    LEDR[17:16] select lines s[1:0]
//    LEDG[0]   multiplexer output o
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex26 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire a = SW[0];
  wire b = SW[1];
  wire c = SW[2];
  wire d = SW[3];
  wire [1:0] s = SW[17:16];
  wire o;

  // ---- device under test: behavioral model ----
  mux4_if_behav dut (
    .a(a), .b(b), .c(c), .d(d),
    .s(s),
    .o(o)
  );

  // ---- outputs ----
  assign LEDR = {s, 12'b0, d, c, b, a};
  assign LEDG = {8'b0, o};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({12'b0, 2'b0, s, 12'b0, 3'b0, o}),
    .on(8'b0001_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex26"
        success = run_example(26, top_code, top_name)
        if success:
            print("EX26 READY!")

    elif ex_num == 27:
        top_code = """// ============================================================================
//  DE2 top level - Example 27: 4-to-1 Multiplexer using case
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[3:0]   data inputs a, b, c, d
//    SW[17:16] select inputs s[1:0]
//    HEX4      select lines s[1:0] (displays 0..3)
//    HEX0      multiplexer output o (0 or 1)
//    LEDR[3:0] data inputs a, b, c, d
//    LEDR[17:16] select lines s[1:0]
//    LEDG[0]   multiplexer output o
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex27 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire a = SW[0];
  wire b = SW[1];
  wire c = SW[2];
  wire d = SW[3];
  wire [1:0] s = SW[17:16];
  wire o;

  // ---- device under test: behavioral model ----
  mux4_case_behav dut (
    .a(a), .b(b), .c(c), .d(d),
    .s(s),
    .o(o)
  );

  // ---- outputs ----
  assign LEDR = {s, 12'b0, d, c, b, a};
  assign LEDG = {8'b0, o};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({12'b0, 2'b0, s, 12'b0, 3'b0, o}),
    .on(8'b0001_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex27"
        success = run_example(27, top_code, top_name)
        if success:
            print("EX27 READY!")

    elif ex_num == 28:
        top_code = """// ============================================================================
//  DE2 top level - Example 28: 4-to-1 Multiplexer with Incomplete Specification
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[3:0]   data inputs a, b, c, d
//    SW[17:16] select inputs s[1:0]
//    HEX4      select lines s[1:0] (displays 0..3)
//    HEX0      multiplexer output o (0 or 1, latched when s=11)
//    LEDR[3:0] data inputs a, b, c, d
//    LEDR[17:16] select lines s[1:0]
//    LEDG[0]   multiplexer output o
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex28 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire a = SW[0];
  wire b = SW[1];
  wire c = SW[2];
  wire d = SW[3];
  wire [1:0] s = SW[17:16];
  wire o;

  // ---- device under test: behavioral model ----
  mux3_latch_behav dut (
    .a(a), .b(b), .c(c), .d(d),
    .s(s),
    .o(o)
  );

  // ---- outputs ----
  assign LEDR = {s, 12'b0, d, c, b, a};
  assign LEDG = {8'b0, o};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({12'b0, 2'b0, s, 12'b0, 3'b0, o}),
    .on(8'b0001_0001),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex28"
        success = run_example(28, top_code, top_name)
        if success:
            print("EX28 READY!")

    elif ex_num == 29:
        top_code = """// ============================================================================
//  DE2 top level - Example 29: 3-to-8 Decoder (One-Hot)
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[2:0]   select input sel (0..7)
//    HEX4      select input sel (0..7)
//    HEX1..0   decoder output res in hex (01, 02, 04, 08, 10, 20, 40, 80)
//    LEDR[7:0] one-hot decoded bits res
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex29 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire [2:0] sel = SW[2:0];
  wire [7:0] res;

  // ---- device under test: behavioral model ----
  dec8_behav dut (
    .sel(sel),
    .res(res)
  );

  // ---- outputs ----
  assign LEDR = {10'b0, res};
  assign LEDG = 9'b0;

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({12'b0, 1'b0, sel, 8'b0, res}),
    .on(8'b0001_0011),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex29"
        success = run_example(29, top_code, top_name)
        if success:
            print("EX29 READY!")

    elif ex_num == 30:
        top_code = """// ============================================================================
//  DE2 top level - Example 30: 3-to-8 Decoder with Don't Care States
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[2:0]   select input sel (0..7)
//    HEX4      select input sel (0..7)
//    HEX1..0   decoder output res in hex
//    LEDR[7:0] decoded bits res (for 0..5, one-hot LED lights up)
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex30 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire [2:0] sel = SW[2:0];
  wire [7:0] res;

  // ---- device under test: behavioral model ----
  dec8_dc_behav dut (
    .sel(sel),
    .res(res)
  );

  // ---- outputs ----
  assign LEDR = {10'b0, res};
  assign LEDG = 9'b0;

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({12'b0, 1'b0, sel, 8'b0, res}),
    .on(8'b0001_0011),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex30"
        success = run_example(30, top_code, top_name)
        if success:
            print("EX30 READY!")

    elif ex_num == 31:
        top_code = """// ============================================================================
//  DE2 top level - Example 31: 8-to-3 Priority Encoder
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[7:0]   priority request inputs sel[7:0] (sel[0] has highest priority)
//    HEX0      encoded output code (0..7)
//    LEDR[7:0] request inputs sel[7:0]
//    LEDR[17:15] encoded output code[2:0]
//    LEDG[0]   valid indicator (|sel)
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex31 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire [7:0] sel = SW[7:0];
  wire [2:0] code;

  // ---- device under test: behavioral model ----
  prio_enc_behav dut (
    .sel(sel),
    .code(code)
  );

  wire valid = |sel;

  // ---- outputs ----
  assign LEDR = {code, 7'b0, sel};
  assign LEDG = {8'b0, valid};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({28'b0, 1'b0, code}),
    .on(valid ? 8'b0000_0001 : 8'b0000_0000),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex31"
        success = run_example(31, top_code, top_name)
        if success:
            print("EX31 READY!")

    elif ex_num == 32:
        top_code = """// ============================================================================
//  DE2 top level - Example 32: Logical Left Shifter (0, 1, 2, 3 positions)
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[7:0]   data input di (displayed on HEX5..4)
//    SW[17:16] shift amount sel (0..3, displayed on HEX6)
//    HEX1..0   shifted output so in hex
//    LEDR[7:0] shifted output so bits
//    LEDR[17:16] shift amount sel
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex32 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire [7:0] di  = SW[7:0];
  wire [1:0] sel = SW[17:16];
  wire [7:0] so;

  // ---- device under test: behavioral model ----
  lshift_behav dut (
    .di(di),
    .sel(sel),
    .so(so)
  );

  // ---- outputs ----
  assign LEDR = {sel, 8'b0, so};
  assign LEDG = 9'b0;

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({4'b0, 2'b0, sel, di, 8'b0, so}),
    .on(8'b0111_0011),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex32"
        success = run_example(32, top_code, top_name)
        if success:
            print("EX32 READY!")

    elif ex_num == 33:
        top_code = """// ============================================================================
//  DE2 top level - Example 33: 8-bit Adder with Carry-In
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[7:0]   input a (displayed on HEX3..2)
//    SW[15:8]  input b (displayed on HEX5..4)
//    SW[16]    carry-in ci (displayed on HEX6)
//    HEX1..0   sum output in hex
//    LEDR[7:0] sum output bits
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex33 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire [7:0] a  = SW[7:0];
  wire [7:0] b  = SW[15:8];
  wire       ci = SW[16];
  wire [7:0] sum;

  // ---- device under test: behavioral model ----
  add_ci_behav dut (
    .a(a),
    .b(b),
    .ci(ci),
    .sum(sum)
  );

  // ---- outputs ----
  assign LEDR = {1'b0, ci, b[7:0], sum};
  assign LEDG = {8'b0, ci};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({3'b0, ci, b, a, sum}),
    .on(8'b0111_1111),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex33"
        success = run_example(33, top_code, top_name)
        if success:
            print("EX33 READY!")

    elif ex_num == 34:
        top_code = """// ============================================================================
//  DE2 top level - Example 34: 8-bit Adder with Carry-Out
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[7:0]   input a (displayed on HEX3..2)
//    SW[15:8]  input b (displayed on HEX5..4)
//    HEX1..0   sum output in hex
//    LEDR[7:0] sum output bits
//    LEDG[0]   carry-out co (1 = overflow/carry)
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex34 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire [7:0] a = SW[7:0];
  wire [7:0] b = SW[15:8];
  wire [7:0] sum;
  wire       co;

  // ---- device under test: behavioral model ----
  add_co_behav dut (
    .a(a),
    .b(b),
    .sum(sum),
    .co(co)
  );

  // ---- outputs ----
  assign LEDR = {co, 1'b0, b[7:0], sum};
  assign LEDG = {8'b0, co};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({8'b0, b, a, sum}),
    .on(8'b0011_1111),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex34"
        success = run_example(34, top_code, top_name)
        if success:
            print("EX34 READY!")

    elif ex_num == 35:
        top_code = """// ============================================================================
//  DE2 top level - Example 35: 8-bit Adder with Carry-In and Carry-Out
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[7:0]   input a (displayed on HEX3..2)
//    SW[15:8]  input b (displayed on HEX5..4)
//    SW[16]    carry-in ci (displayed on HEX6)
//    HEX1..0   sum output in hex
//    HEX7      carry-out co (0 or 1)
//    LEDR[7:0] sum output bits
//    LEDG[0]   carry-out co
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex35 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire [7:0] a  = SW[7:0];
  wire [7:0] b  = SW[15:8];
  wire       ci = SW[16];
  wire [7:0] sum;
  wire       co;

  // ---- device under test: behavioral model ----
  add_cico_behav dut (
    .a(a),
    .b(b),
    .ci(ci),
    .sum(sum),
    .co(co)
  );

  // ---- outputs ----
  assign LEDR = {co, ci, b[7:0], sum};
  assign LEDG = {8'b0, co};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({3'b0, co, 3'b0, ci, b, a, sum}),
    .on(8'b1111_1111),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex35"
        success = run_example(35, top_code, top_name)
        if success:
            print("EX35 READY!")

    elif ex_num == 36:
        top_code = """// ============================================================================
//  DE2 top level - Example 36: 8-bit Adder / Subtractor
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[7:0]   input a (displayed on HEX3..2)
//    SW[15:8]  input b (displayed on HEX5..4)
//    SW[16]    operation oper (0 = a + b, 1 = a - b, displayed on HEX6)
//    HEX1..0   result res in hex
//    LEDR[7:0] result res bits
//    LEDG[0]   subtraction indicator (oper)
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex36 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire [7:0] a    = SW[7:0];
  wire [7:0] b    = SW[15:8];
  wire       oper = SW[16];
  wire [7:0] res;

  // ---- device under test: behavioral model ----
  addsub_behav dut (
    .a(a),
    .b(b),
    .oper(oper),
    .res(res)
  );

  // ---- outputs ----
  assign LEDR = {1'b0, oper, b[7:0], res};
  assign LEDG = {8'b0, oper};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({4'b0, 3'b0, oper, b, a, res}),
    .on(8'b0111_1111),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex36"
        success = run_example(36, top_code, top_name)
        if success:
            print("EX36 READY!")

    elif ex_num == 37:
        top_code = """// ============================================================================
//  DE2 top level - Example 37: Unsigned 8-bit Greater-or-Equal Comparator
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[7:0]   input a (displayed on HEX3..2)
//    SW[15:8]  input b (displayed on HEX5..4)
//    HEX0      comparator output cmp (1 = a >= b, 0 = a < b)
//    LEDR[7:0] input a bits
//    LEDR[15:8] input b bits
//    LEDG[0]   comparator output cmp
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex37 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire [7:0] a = SW[7:0];
  wire [7:0] b = SW[15:8];
  wire cmp;

  // ---- device under test: behavioral model ----
  cmp_ge_behav dut (
    .a(a),
    .b(b),
    .cmp(cmp)
  );

  // ---- outputs ----
  assign LEDR = {2'b0, b, a};
  assign LEDG = {8'b0, cmp};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({8'b0, b, a, 7'b0, cmp}),
    .on(8'b0011_1101),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex37"
        success = run_example(37, top_code, top_name)
        if success:
            print("EX37 READY!")

    elif ex_num == 38:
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

    elif ex_num == 39:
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

    elif ex_num == 40:
        top_code = """// ============================================================================
//  DE2 top level - Example 40: Pipelined 18x18 Multiplier (Inside always block)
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
module de2_top_ex40 #(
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
  mult_p2_behav dut (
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
        top_name = "de2_top_ex40"
        success = run_example(40, top_code, top_name)
        if success:
            print("EX40 READY!")

    elif ex_num == 43:
        top_code = """// ============================================================================
//  DE2 top level - Example 43: Pipelined 18x18 Multiplier (Array of Registers)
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
module de2_top_ex43 #(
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
  mult_p3_behav dut (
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
        top_name = "de2_top_ex43"
        success = run_example(43, top_code, top_name)
        if success:
            print("EX43 READY!")

    elif ex_num == 44:
        top_code = """// ============================================================================
//  DE2 top level - Example 44: Pipelined Multiplier-Adder (res = a * b + c)
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[7:0]   input a (displayed on HEX5..4)
//    SW[11:8]  input b (displayed on HEX6)
//    SW[15:12] input c (displayed on HEX7)
//    HEX3..0   result res = a * b + c (16 bits)
//    CLOCK_50  50MHz on-board clock drives pipeline registers
//    LEDR[15:0] inputs {c, b, a}
//    LEDG[7:0] res[7:0]
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex44 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire [7:0]  a = SW[7:0];
  wire [7:0]  b = {4'b0, SW[11:8]};
  wire [7:0]  c = {4'b0, SW[15:12]};
  wire [15:0] res;

  // ---- device under test: behavioral model ----
  multadd_behav dut (
    .clk(CLOCK_50),
    .a(a),
    .b(b),
    .c(c),
    .res(res)
  );

  // ---- outputs ----
  assign LEDR = SW;
  assign LEDG = {1'b0, res[7:0]};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({SW[15:12], SW[11:8], a, res}),
    .on(8'b1111_1111),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex44"
        success = run_example(44, top_code, top_name)
        if success:
            print("EX44 READY!")

    elif ex_num == 45:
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

    elif ex_num == 46:
        top_code = """// ============================================================================
//  DE2 top level - Example 46: 32x4-bit Synchronous RAM (Read-First)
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
module de2_top_ex46 #(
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
  ram_rf_behav dut (
    .clk(CLOCK_50),
    .en(en),
    .we(we),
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
        top_name = "de2_top_ex46"
        success = run_example(46, top_code, top_name)
        if success:
            print("EX46 READY!")

    elif ex_num == 47:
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

    elif ex_num == 48:
        top_code = """// ============================================================================
//  DE2 top level - Example 48: 32x4-bit Synchronous RAM (No-Change)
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
module de2_top_ex48 #(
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
  ram_nc_behav dut (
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
        top_name = "de2_top_ex48"
        success = run_example(48, top_code, top_name)
        if success:
            print("EX48 READY!")

    elif ex_num == 49:
        top_code = """// ============================================================================
//  DE2 top level - Example 49: 32x4-bit Synchronous RAM (Asynchronous Read)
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
module de2_top_ex49 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire we = SW[17];
  wire [4:0] a = SW[8:4];
  wire [3:0] di = SW[3:0];
  wire [3:0] dout;

  // ---- device under test: behavioral model ----
  ram_ar_behav dut (
    .clk(CLOCK_50),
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
        top_name = "de2_top_ex49"
        success = run_example(49, top_code, top_name)
        if success:
            print("EX49 READY!")

    elif ex_num == 50:
        top_code = """// ============================================================================
//  DE2 top level - Example 50: 32x4-bit Synchronous RAM (False Sync Read)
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
module de2_top_ex50 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire we = SW[17];
  wire [4:0] a = SW[8:4];
  wire [3:0] di = SW[3:0];
  wire [3:0] dout;

  // ---- device under test: behavioral model ----
  ram_fsr_behav dut (
    .clk(CLOCK_50),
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
        top_name = "de2_top_ex50"
        success = run_example(50, top_code, top_name)
        if success:
            print("EX50 READY!")

    elif ex_num == 51:
        top_code = """// ============================================================================
//  DE2 top level - Example 51: 32x4-bit Synchronous RAM (True Sync Read)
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
module de2_top_ex51 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire we = SW[17];
  wire [4:0] a = SW[8:4];
  wire [3:0] di = SW[3:0];
  wire [3:0] dout;

  // ---- device under test: behavioral model ----
  ram_sr_behav dut (
    .clk(CLOCK_50),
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
        top_name = "de2_top_ex51"
        success = run_example(51, top_code, top_name)
        if success:
            print("EX51 READY!")

    elif ex_num == 52:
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

    elif ex_num == 53:
        top_code = """// ============================================================================
//  DE2 top level - Example 53: 32x4-bit Dual-Port RAM (Asynchronous Read)
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[3:0]   data in di (displayed on HEX6)
//    SW[8:4]   Port A address a[4:0] (displayed on HEX5..4)
//    SW[13:9]  Port B address dpra[4:0] (displayed on HEX3..2)
//    SW[17]    write enable we (displayed on HEX7, 1 = write, 0 = read)
//    HEX1      Port A data out spo
//    HEX0      Port B data out dpo
//    CLOCK_50  50MHz system clock
//    LEDR[17:0] SW switches
//    LEDG[0]   we indicator
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex53 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire we = SW[17];
  wire [4:0] a = SW[8:4];
  wire [4:0] dpra = SW[13:9];
  wire [3:0] di = SW[3:0];
  wire [3:0] spo;
  wire [3:0] dpo;

  // ---- device under test: behavioral model ----
  dpram_ar_behav dut (
    .clk(CLOCK_50),
    .we(we),
    .a(a),
    .dpra(dpra),
    .di(di),
    .spo(spo),
    .dpo(dpo)
  );

  // ---- outputs ----
  assign LEDR = SW;
  assign LEDG = {8'b0, we};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({3'b0, we, di, 3'b0, a, 3'b0, dpra, spo, dpo}),
    .on(8'b1111_1111),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex53"
        success = run_example(53, top_code, top_name)
        if success:
            print("EX53 READY!")

    elif ex_num == 54:
        top_code = """// ============================================================================
//  DE2 top level - Example 54: 32x4-bit Dual-Port RAM (False Sync Read)
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[3:0]   data in di (displayed on HEX6)
//    SW[8:4]   Port A address a[4:0] (displayed on HEX5..4)
//    SW[13:9]  Port B address dpra[4:0] (displayed on HEX3..2)
//    SW[17]    write enable we (displayed on HEX7, 1 = write, 0 = read)
//    HEX1      Port A data out spo
//    HEX0      Port B data out dpo
//    CLOCK_50  50MHz system clock
//    LEDR[17:0] SW switches
//    LEDG[0]   we indicator
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex54 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire we = SW[17];
  wire [4:0] a = SW[8:4];
  wire [4:0] dpra = SW[13:9];
  wire [3:0] di = SW[3:0];
  wire [3:0] spo;
  wire [3:0] dpo;

  // ---- device under test: behavioral model ----
  dpram_fsr_behav dut (
    .clk(CLOCK_50),
    .we(we),
    .a(a),
    .dpra(dpra),
    .di(di),
    .spo(spo),
    .dpo(dpo)
  );

  // ---- outputs ----
  assign LEDR = SW;
  assign LEDG = {8'b0, we};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({3'b0, we, di, 3'b0, a, 3'b0, dpra, spo, dpo}),
    .on(8'b1111_1111),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex54"
        success = run_example(54, top_code, top_name)
        if success:
            print("EX54 READY!")

    elif ex_num == 55:
        top_code = """// ============================================================================
//  DE2 top level - Example 55: 32x4-bit Dual-Port RAM (True Sync Read)
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[3:0]   data in di (displayed on HEX6)
//    SW[8:4]   Port A address a[4:0] (displayed on HEX5..4)
//    SW[13:9]  Port B address dpra[4:0] (displayed on HEX3..2)
//    SW[17]    write enable we (displayed on HEX7, 1 = write, 0 = read)
//    HEX1      Port A data out spo
//    HEX0      Port B data out dpo
//    CLOCK_50  50MHz system clock
//    LEDR[17:0] SW switches
//    LEDG[0]   we indicator
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex55 #(
  parameter [31:0] STUDENT_ID = 32'h00022093
) (
  input         CLOCK_50,
  input  [3:0]  KEY,
  input  [17:0] SW,
  output [17:0] LEDR,
  output [8:0]  LEDG,
  output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);

  wire we = SW[17];
  wire [4:0] a = SW[8:4];
  wire [4:0] dpra = SW[13:9];
  wire [3:0] di = SW[3:0];
  wire [3:0] spo;
  wire [3:0] dpo;

  // ---- device under test: behavioral model ----
  dpram_sr_behav dut (
    .clk(CLOCK_50),
    .we(we),
    .a(a),
    .dpra(dpra),
    .di(di),
    .spo(spo),
    .dpo(dpo)
  );

  // ---- outputs ----
  assign LEDR = SW;
  assign LEDG = {8'b0, we};

  de2_hex8 #(.STUDENT_ID(STUDENT_ID)) u_disp (
    .val({3'b0, we, di, 3'b0, a, 3'b0, dpra, spo, dpo}),
    .on(8'b1111_1111),
    .show_id(~KEY[3]),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );

endmodule
"""
        top_name = "de2_top_ex55"
        success = run_example(55, top_code, top_name)
        if success:
            print("EX55 READY!")

    elif ex_num == 56:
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

    elif ex_num == 57:
        top_code = """// ============================================================================
//  DE2 top level - Example 57: ROM with Registered Output
//  Student : Nguyen Hong Hai Nguyen        ID : EEEEIU22093 / 22093
//  Board mapping
//    SW[3:0]   address addr[3:0] (displayed on HEX5..4)
//    HEX0      data out
//    CLOCK_50  50MHz system clock
//    LEDR[3:0] addr bits
//    LEDG[3:0] data bits
//    KEY[3]    hold to show student ID on HEX7..HEX0
// ============================================================================
module de2_top_ex57 #(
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
  rom_ro_behav dut (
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
        top_name = "de2_top_ex57"
        success = run_example(57, top_code, top_name)
        if success:
            print("EX57 READY!")

    elif ex_num == 58:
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

    elif ex_num == 59:
        top_code = """// ============================================================================
//  DE2 top level - Example 59: Finite State Machine (Single always block)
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
module de2_top_ex59 #(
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
  fsm1_behav dut (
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
        top_name = "de2_top_ex59"
        success = run_example(59, top_code, top_name)
        if success:
            print("EX59 READY!")

    elif ex_num == 60:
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






















