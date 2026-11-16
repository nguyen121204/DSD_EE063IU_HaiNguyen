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
│   └── Lab04_CPU_BuildingBlocks/  # Single-cycle MIPS datapath: PC, RegFile, ALU, Instruction Memory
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
