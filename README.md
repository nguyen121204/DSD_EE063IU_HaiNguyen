# EE063IU — Digital System Design (Thiết kế Hệ thống Số)

[![Verilog](https://img.shields.io/badge/HDL-Verilog%20%7C%20SystemVerilog-blue.svg)](https://en.wikipedia.org/wiki/Verilog)
[![VHDL](https://img.shields.io/badge/HDL-VHDL%202008-green.svg)](https://en.wikipedia.org/wiki/VHDL)
[![FPGA](https://img.shields.io/badge/FPGA-Altera%20DE2--115%20(Cyclone%20IV)-orange.svg)](https://www.intel.com/content/www/us/en/products/programmable/fpga.html)
[![EDA Playground](https://img.shields.io/badge/Simulation-EDA%20Playground-purple.svg)](https://www.edaplayground.com/)
[![Quartus](https://img.shields.io/badge/Synthesis-Intel%20Quartus%20Prime-red.svg)](https://www.intel.com/content/www/us/en/software/programmable/quartus-prime/overview.html)

This repository contains the complete coursework, lab experiments, simulation models, testbenches, homework assignments, and CPU building blocks for **EE063IU: Digital System Design** at **International University – Vietnam National University, Ho Chi Minh City (VNU-HCM)**.

---

## 👨‍🎓 Student & Course Information

- **Student Name:** Nguyen Hong Hai Nguyen
- **Student ID:** `EEEEIU22093`
- **Class / Group:** EE063IU - Group 1
- **Course:** EE063IU – Digital System Design (DSD)
- **Institution:** School of Electrical Engineering – International University (VNU-HCM)
- **Instructor:** Vo Minh Thanh, M.Eng.
- **Hardware Platform:** Terasic Altera DE2-115 FPGA Kit (Cyclone IV E `EP4CE115F29C7N`)

---

## 📂 Repository Structure

```text
EE063IU-Digital-System-Design/
├── README.md                      # Comprehensive course overview and documentation
├── .gitignore                     # Git ignore rules for Quartus, ModelSim, and EDA artifacts
├── 01_Lectures/                   # Lecture slides, concept notes, and timing cheatsheets
├── 02_Labs/                       # Laboratory experiments on the DE2-115 FPGA Board
│   ├── Lab01_Combinational/       # Basic logic gates, adders, and multiplexers
│   ├── Lab02_Sequential_ALU/      # 7-seg decoder, 4-bit ALU, Latches/FFs, Counters, LFSR
│   ├── Lab03_FSM_Memory/          # Edge detectors, Sequence detectors (1011), Traffic light, ROM, RAM
│   ├── lab4/                      # Lab 4 official package & 10 single-cycle MIPS experiments
│   │   ├── board/                 # Top-level modules (lab4_e1_top .. lab4_e10_top, lab4_board.v)
│   │   ├── rtl/                   # MIPS building blocks (flopenr, adder, alu, regfile, imem, dmem...)
│   │   ├── report_images/         # Live hardware photos, RTL schematics & compilation reports
│   │   └── tb/                    # Self-checking testbenches with reference models
│   └── lab4_ex1/                  # Active Quartus synthesis build environment
├── 03_HW_Exercises/               # Homework assignments & verified simulation packages
│   ├── HW4_Digital_Logic_Review/  # Complete 3-model (Str/DF/Beh) Verilog & VHDL implementations
│   └── HW5_Sequential_Logic_DE2/  # Sequential exercises & DE2 implementation
├── 04_Exams_Notes/                # Midterm and Final review summaries
└── 05_Textbooks_References/       # Reference manuals, DDCA textbook notes, DE2-115 pin mappings
```

---

## 🧪 Homework 4 — Verified EDA Playground Projects

Every problem is implemented in **three models** (*Structural, Dataflow, Behavioral*) across **both Verilog and VHDL**, verified with self-checking testbenches (`Errors = 0`) and public interactive EDA Playground share links:

| # | Problem Name | Verilog (Icarus 12.0) | VHDL (GHDL 5.1.1 --std=08) | Status |
|:---:|:---|:---:|:---:|:---:|
| **Part A** | 1-bit Full Subtractor | [Verilog Link](https://www.edaplayground.com/x/bDNM) | [VHDL Link](https://www.edaplayground.com/x/nYiT) | `PASS (Errors = 0)` |
| **B1** | 4-bit Prime Number Detector | [Verilog Link](https://www.edaplayground.com/x/p6Vr) | [VHDL Link](https://www.edaplayground.com/x/dNUu) | `PASS (Errors = 0)` |
| **B2** | 74HC138 3-to-8 Active-Low Decoder | [Verilog Link](https://www.edaplayground.com/x/NFg6) | [VHDL Link](https://www.edaplayground.com/x/Ze7d) | `PASS (Errors = 0)` |
| **B3** | BCD-to-Excess-3 Code Converter | [Verilog Link](https://www.edaplayground.com/x/Caja) | [VHDL Link](https://www.edaplayground.com/x/JXJq) | `PASS (Errors = 0)` |
| **B4** | 1-Digit BCD Adder with Correction | [Verilog Link](https://www.edaplayground.com/x/QTt5) | [VHDL Link](https://www.edaplayground.com/x/gfEe) | `PASS (Errors = 0)` |
| **B5** | 4-bit LFSR Pseudo-Random Generator | [Verilog Link](https://www.edaplayground.com/x/Ejs8) | [VHDL Link](https://www.edaplayground.com/x/FHdW) | `PASS (Errors = 0)` |
| **B6** | Moore 1101 Sequence Detector | [Verilog Link](https://www.edaplayground.com/x/FqQu) | [VHDL Link](https://www.edaplayground.com/x/YZYs) | `PASS (Errors = 0)` |
| **Bonus**| Mealy Serial Two's Complementer | [Verilog Link](https://www.edaplayground.com/x/wAhJ) | [VHDL Link](https://www.edaplayground.com/x/eW87) | `PASS (Errors = 0)` |

---

## 🔬 Lab 4 — Basic Building Blocks of the Single-Cycle Microprocessor

Detailed documentation, RTL block diagrams, testbench walkthroughs, and hardware evidence are cataloged in [**02_Labs/lab4/README.md**](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/README.md).

Lab 4 constructs all ten essential building blocks of the **Single-Cycle MIPS Microprocessor** (DDCA Chapter 7 & Lecture 9) on the physical **Terasic Altera DE2-115 FPGA** kit (`EP4CE115F29C7N`). Every module is designed in Verilog, synthesized in Intel Quartus Prime Lite 20.1, and demonstrated on physical hardware using `SW[17:0]`, `KEY[3:0]`, `LEDR[17:0]`, `LEDG[8:0]`, and 8-digit 7-segment displays `HEX7..HEX0`.

### 📌 Summary of Experiments & Status

| Exp | Module Name | Top-Level Entity | Description & Function | Status | Evidence Files |
|:---:|:---|:---|:---|:---:|:---|
| **E1** | `flopenr` / `flopr` | `lab4_e1_top` | 32-bit Program Counter (PC) with async reset & clock enable (`KEY0` single-pulse load, `KEY1` reset) | **100% Verified on Board** | [RTL Viewer](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_ex1_rtl_viewer.png) • [Flow Summary](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_ex1_compilation_flow_summary.png) • [Photo Key0](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_ex1_board_key0_press.jpg) • [Photo SW 000F](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_ex1_board_sw_000F.jpg) |
| **E2** | `adder` | `lab4_e2_top` | 32-bit combinational adder without carry (for $PC+4$ and branch target address) | **100% Verified on Board** | [RTL Viewer](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e2_rtl_viewer.png) • [Flow Summary](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e2_flow_summary.png) • [Photo 12+36=48](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e2_board_12_plus_36_eq_48.jpg) • [Photo 72+36=A8](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e2_board_72_plus_36_eq_A8.jpg) |
| **E3** | `pc_inc` | `lab4_e3_top` | Instruction address incrementer datapath ($PC = PC + 4$) connecting `flopenr` + `adder` with manual single-step (`KEY0`) and auto 1-second run mode (`SW17=1`) | **100% Verified on Board** | [RTL Viewer](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e3_rtl_viewer.png) • [Photo PC=04/08](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e3_board_0004_0008.jpg) • [Photo PC=14/18](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e3_board_0014_0018.jpg) |
| **E4** | `imem` | `lab4_e4_top` | $64 \times 32$-bit Instruction Memory ROM loaded via `$readmemh("lab4_prog.dat")`; word address $a = PC[7:2]$ | **100% Verified on Board** | [RTL Viewer](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e4_rtl_viewer.png) • [Flow Summary](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e4_flow_summary.png) • [Photo Word 0](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e4_board_word0_20080020.jpg) • [Photo Word 1](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e4_board_word1_20090037.jpg) |
| **E5** | `fetch` | `lab4_e5_top` | Complete Instruction Fetch Datapath ($PC \to \text{imem} \to \text{instruction}$) advancing 4 bytes per clock cycle | **100% Verified on Board** | [Photo PC=0 Instr=20080020](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e5_board_pc0_instr_20080020.jpg) • [Photo PC=4 Instr=20090037](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e5_board_pc4_instr_20090037.jpg) |
| **E6** | `mux2`, `signext`, `sl2` | `lab4_e6_top` | Datapath steering: 2-to-1 multiplexer, 16-to-32 bit sign extension, and shift-left-2 unit | *Pending Session 2* | Prepared in `02_Labs/lab4/rtl/` |
| **E7** | `regfile` | `lab4_e7_top` | $32 \times 32$-bit dual-read single-write MIPS Register File ($R0 \equiv 0$) | *Pending Session 2* | Prepared in `02_Labs/lab4/rtl/` |
| **E8** | `alu` | `lab4_e8_top` | 32-bit Arithmetic Logic Unit (AND, OR, ADD, SUB, SLT) with combinational `zero` flag | *Pending Session 2* | Prepared in `02_Labs/lab4/rtl/` |
| **E9** | `dmem` | `lab4_e9_top` | $64 \times 32$-bit synchronous-write asynchronous-read Data Memory (RAM) | *Pending Session 2* | Prepared in `02_Labs/lab4/rtl/` |
| **E10**| `rtype_dp` | `lab4_e10_top` | Execution Datapath integration: Register File + ALU executing R-type instructions | *Pending Session 2* | Prepared in `02_Labs/lab4/rtl/` |

---

## 🛠️ Simulation & Synthesis Toolchain

### 1. Local Simulation with Icarus Verilog
```bash
# Compile and simulate SystemVerilog / Verilog
iverilog -g2012 -Wall -o sim testbench.sv design.sv
vvp sim
```

### 2. Local Simulation with GHDL (VHDL-2008)
```bash
# Analyze, elaborate, and run VHDL
ghdl -a --std=08 design.vhd testbench.vhd
ghdl -e --std=08 tb
ghdl -r --std=08 tb --vcd=dump.vcd
```

### 3. FPGA Synthesis with Intel Quartus Prime Lite 20.1
```bash
# Full synthesis flow on Cyclone IV EP4CE115F29C7N
quartus_sh --flow compile project_name
```

---

## 📜 Academic Integrity & License
All source code and documentation are prepared for academic review and coursework portfolio under the curriculum of International University (VNU-HCM).  
Copyright © 2026 Nguyen Hong Hai Nguyen (EEEEIU22093).
