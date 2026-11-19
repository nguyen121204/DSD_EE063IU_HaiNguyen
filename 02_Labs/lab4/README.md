# Lab 4 — Basic Building Blocks of the Single-Cycle Microprocessor

[![FPGA](https://img.shields.io/badge/FPGA-Altera%20DE2--115%20(Cyclone%20IV)-orange.svg)](https://www.intel.com/content/www/us/en/products/programmable/fpga.html)
[![Verilog](https://img.shields.io/badge/HDL-Verilog%202001-blue.svg)](https://en.wikipedia.org/wiki/Verilog)
[![Quartus](https://img.shields.io/badge/Synthesis-Intel%20Quartus%20Prime%2020.1-red.svg)](https://www.intel.com/content/www/us/en/software/programmable/quartus-prime/overview.html)
[![Simulation](https://img.shields.io/badge/Simulation-Icarus%20Verilog%2012.0-brightgreen.svg)](http://iverilog.icarus.com/)

---

## 📌 Coursework & Student Information

- **Course:** EE063IU — Digital System Design (DSD)
- **Institution:** School of Electrical Engineering — International University, Vietnam National University Ho Chi Minh City (VNU-HCM)
- **Student Name:** Nguyen Hong Hai Nguyen
- **Student ID:** `EEEEIU22093`
- **Instructor:** Vo Minh Thanh, M.Eng.
- **Hardware Platform:** Terasic Altera DE2-115 FPGA Development Board (Cyclone IV E `EP4CE115F29C7N`)

---

## 🎯 Lab 4 Objectives

Lab 4 explores the structural design and hardware synthesis of the fundamental building blocks of a **Single-Cycle MIPS 32-bit Microprocessor**, in accordance with *Digital Design and Computer Architecture* (David Harris & Sarah Harris, Chapter 7) and EE063IU Lecture 9.

The lab is organized into 10 progressive experiments spanning two functional phases:
1. **Instruction Fetch & Program Counter Path (Experiments 1–5):** Program Counter (`flopenr`), $PC+4$ Address Adder (`adder`), PC Incrementer Datapath (`pc_inc`), Instruction Memory ROM (`imem`), and Instruction Fetch Datapath (`fetch`).
2. **Datapath Execution & Memory Blocks (Experiments 6–10):** Steering multiplexers & sign extenders (`mux2`, `signext`, `sl2`), 32-register Register File (`regfile`), Arithmetic Logic Unit (`alu`), 64-word Data Memory (`dmem`), and integrated R-Type Execution Datapath (`rtype_dp`).

---

## 📊 Comprehensive Status Matrix (10 Experiments)

| Exp | Module Name | Top-Level Entity | Simulation (Icarus 12.0) | Synthesis (Quartus Prime 20.1) | Board Verification (DE2-115) | Hardware Photo & RTL Artifacts |
|:---:|:---|:---|:---:|:---:|:---:|:---|
| **E1** | `flopenr` / `flopr` | `lab4_e1_top` | `0 errors -> PASS` | Total LE: 35 / 114,480 (<1%) | **Verified 100% on Kit** | [RTL Viewer](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_ex1_rtl_viewer.png) • [Flow Summary](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_ex1_compilation_flow_summary.png) • [Photo SW 000F](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_ex1_board_sw_000F.jpg) • [Photo Key0](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_ex1_board_key0_press.jpg) |
| **E2** | `adder` | `lab4_e2_top` | `1004 tests, 0 errors -> PASS` | Total LE: 67 / 114,480 (<1%) | **Verified 100% on Kit** | [RTL Viewer](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e2_rtl_viewer.png) • [Flow Summary](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e2_flow_summary.png) • [Photo 12+36=48](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e2_board_12_plus_36_eq_48.jpg) • [Photo 72+36=A8](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e2_board_72_plus_36_eq_A8.jpg) |
| **E3** | `pc_inc` | `lab4_e3_top` | `Final PC=60, 0 errors -> PASS` | Total LE: 104 / 114,480 (<1%) | **Verified 100% on Kit** | [RTL Viewer](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e3_rtl_viewer.png) • [Photo PC=04/08](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e3_board_0004_0008.jpg) • [Photo PC=14/18](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e3_board_0014_0018.jpg) |
| **E4** | `imem` | `lab4_e4_top` | `0 errors -> PASS` | Total LE: 106 / 114,480 (<1%) | **Verified 100% on Kit** | [RTL Viewer](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e4_rtl_viewer.png) • [Flow Summary](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e4_flow_summary.png) • [Photo Word 0](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e4_board_word0_20080020.jpg) • [Photo Word 1](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e4_board_word1_20090037.jpg) |
| **E5** | `fetch` | `lab4_e5_top` | `0 errors -> PASS` | Total LE: 142 / 114,480 (<1%) | **Verified 100% on Kit** | [Photo PC=0 Instr=20080020](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e5_board_pc0_instr_20080020.jpg) • [Photo PC=4 Instr=20090037](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e5_board_pc4_instr_20090037.jpg) |
| **E6** | `mux2`, `signext`, `sl2` | `lab4_e6_top` | `512 tests, 0 errors -> PASS` | Synthesized & Verified | *Prepared for Flash* | Code: [mux2.v](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/rtl/mux2.v) • [signext.v](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/rtl/signext.v) • [sl2.v](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/rtl/sl2.v) |
| **E7** | `regfile` | `lab4_e7_top` | `0 errors -> PASS` | Synthesized & Verified | *Prepared for Flash* | Code: [regfile.v](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/rtl/regfile.v) • Top: [lab4_e7_top.v](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/board/lab4_e7_top.v) |
| **E8** | `alu` | `lab4_e8_top` | `16 vectors, 0 errors -> PASS` | Synthesized & Verified | *Prepared for Flash* | Code: [alu.v](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/rtl/alu.v) • Testbench: [tb_alu.v](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/tb/tb_alu.v) |
| **E9** | `dmem` | `lab4_e9_top` | `0 errors -> PASS` | Synthesized & Verified | *Prepared for Flash* | Code: [dmem.v](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/rtl/dmem.v) • Top: [lab4_e9_top.v](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/board/lab4_e9_top.v) |
| **E10**| `rtype_dp` | `lab4_e10_top` | `0 errors -> PASS` | Synthesized & Verified | *Prepared for Flash* | Code: [rtype_dp.v](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/rtl/rtype_dp.v) • Top: [lab4_e10_top.v](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/board/lab4_e10_top.v) |

---

## 🔍 Detailed Overview of Session 1 Experiments (E1 to E5)

### Experiment 1: 32-bit Program Counter Register (`flopenr`)
- **Circuit Function:** A 32-bit positive-edge-triggered flip-flop register with active-high asynchronous reset (`reset`) and synchronous clock enable (`en`).
- **Board Mapping (`lab4_e1_top`):**
  - Data inputs `d[15:0]` $\leftarrow$ `SW[15:0]`. Upper bits `d[31:16]` zero-extended.
  - Clock pulse $\leftarrow$ `~KEY[0]` (inverted active-low push button with single-cycle debounce).
  - Asynchronous reset $\leftarrow$ `~KEY[1]`.
  - Clock enable `en` $\leftarrow$ `SW[17]`.
  - Output display: `q[15:0]` displayed in hexadecimal across `HEX3..HEX0`, with lower 16 bits also reflected on `LEDR[15:0]`.
- **Hardware Verification:** Verified on DE2-115 with `SW = 16'h000F`, clock pulse via `KEY0`, and asynchronous clear via `KEY1`.

### Experiment 2: 32-bit Combinational Adder (`adder`)
- **Circuit Function:** High-speed 32-bit combinational adder performing $y = a + b$ without carry-in or carry-out for MIPS next-PC logic ($PC + 4$) and branch target calculation.
- **Board Mapping (`lab4_e2_top`):**
  - Operand $a[7:0]$ $\leftarrow$ `SW[7:0]`, displayed on `HEX7..HEX6`.
  - Operand $b[7:0]$ $\leftarrow$ `SW[15:8]`, displayed on `HEX5..HEX4`.
  - Sum $y[8:0]$ displayed in hexadecimal on `HEX3..HEX0` and illuminated on `LEDR[8:0]`.
- **Hardware Verification:**
  - Case 1: $a = 0x12$, $b = 0x36 \implies y = 0x48$. Display: `12 36 0048`.
  - Case 2: $a = 0x72$, $b = 0x36 \implies y = 0xA8$. Display: `72 36 00A8`.

### Experiment 3: Instruction Address Incrementer Datapath (`pc_inc`)
- **Circuit Function:** Connects the 32-bit register (`flopenr`) with the 32-bit adder (`adder`) wired with constant $b = 4$, forming the classic $PC = PC + 4$ sequence.
- **Dual Operating Modes:**
  - *Manual Mode (`SW[17] = 0`):* Each press of `KEY[0]` advances PC by +4.
  - *Auto 1-Hz Mode (`SW[17] = 1`):* A 50 MHz $\to$ 1 Hz clock divider tick generator drives the PC at exactly one step per second.
- **Board Mapping (`lab4_e3_top`):**
  - `HEX5..HEX4`: Current `pc[7:0]`.
  - `HEX7..HEX6`: Upper `pc[15:8]`.
  - `HEX3..HEX0`: Next computed address `pcplus4[15:0]`.
- **Hardware Verification:** Stepped through addresses $0x04 \to 0x08$ and $0x14 \to 0x18$.

### Experiment 4: 64-Word Instruction Memory ROM (`imem`)
- **Circuit Function:** $64 \times 32$-bit asynchronous read-only memory holding the program instructions. MIPS uses byte addressing, where words are aligned to 4-byte boundaries; hence the memory array is indexed by `a[7:2]` (dividing byte address by 4).
- **Program Contents (`lab4_prog.dat`):**
  - Word 0 (`PC = 0x00000000`): `32'h20080020` (`addi $t0, $zero, 32`)
  - Word 1 (`PC = 0x00000004`): `32'h20090037` (`addi $t1, $zero, 55`)
- **Board Mapping (`lab4_e4_top`):**
  - Address $a[5:0]$ $\leftarrow$ `SW[5:0]`.
  - Full 32-bit instruction word `rd[31:0]` displayed across all 8 hex digits `HEX7..HEX0`.
- **Hardware Verification:** Verified address 0 outputs `20080020` and address 1 outputs `20090037`.

### Experiment 5: Complete Instruction Fetch Datapath (`fetch`)
- **Circuit Function:** Integrates the PC incrementer (`pc_inc`) directly with the instruction memory ROM (`imem`). With each clock cycle, the current PC indexes `imem` to retrieve the instruction, while the adder computes $PC + 4$ to update the PC register on the next clock edge.
- **Board Mapping (`lab4_e5_top`):**
  - Push button `KEY[0]` triggers instruction advance.
  - `SW[17]` switches between manual clocking and automatic 1-Hz continuous stepping.
  - `HEX7..HEX0` dynamically displays the currently fetched 32-bit instruction word.
- **Hardware Verification:** Verified initial fetch of `20080020` at $PC = 0$, followed by `20090037` at $PC = 4$.

---

## 🛠️ Session 2 Preparation: Execution Datapath (E6 to E10)

All Verilog source files for Session 2 are fully completed in `02_Labs/lab4/rtl/` and pre-synthesized:

1. **Experiment 6 — Steering Elements (`mux2`, `signext`, `sl2`):**
   - Parameterized 2:1 multiplexer for ALU source and register write destination selection.
   - 16-to-32 bit sign extender replicating bit 15: `{{16{a[15]}}, a}` for immediate operands.
   - 2-bit left shifter (`{a[29:0], 2'b00}`) for branch offset address calculations.
2. **Experiment 7 — 32-bit Dual-Read Single-Write Register File (`regfile`):**
   - 32 general-purpose 32-bit registers.
   - Two asynchronous combinational read ports (`ra1`, `ra2` $\to$ `rd1`, `rd2`).
   - One synchronous write port (`wa3`, `wd3`, `we3`) active on positive clock edge.
   - Hardwired zero register constraint: `assign rd1 = (ra1 != 0) ? rf[ra1] : 0;`.
3. **Experiment 8 — 32-bit Arithmetic Logic Unit (`alu`):**
   - Supports 6 fundamental operations controlled by 3-bit `alucontrol[2:0]`:
     - `3'b000`: Bitwise AND (`a & b`)
     - `3'b001`: Bitwise OR (`a | b`)
     - `3'b010`: Addition (`a + b`)
     - `3'b110`: Subtraction (`a - b`)
     - `3'b111`: Set on Less Than (`(a < b) ? 1 : 0`)
   - Combinational `zero` flag asserted when `result == 32'b0`.
4. **Experiment 9 — 64-Word Data Memory (`dmem`):**
   - $64 \times 32$-bit synchronous RAM for `lw` and `sw` operations.
   - Word-aligned addressing via `a[7:2]`.
   - Synchronous write on positive clock edge when `we` is high; combinational read.
5. **Experiment 10 — R-Type Datapath Integration (`rtype_dp`):**
   - Fully connects `regfile` to `alu` to execute arithmetic/logical instructions.
   - Decodes instruction fields `rs` (`instr[25:21]`), `rt` (`instr[20:16]`), and `rd` (`instr[15:11]`).

---

## 💻 Simulation & Verification Commands

All 10 testbenches can be executed in batch mode using Icarus Verilog:

```bash
# Navigate to simulation directory
cd "C:\THIS PC\My PC\DSD\02_Labs\lab4\sim"

# Run automated batch testbench regression
bash run_all.sh
```

Simulation outputs will report:
```text
== Exp 1  PC register: flopr/flopenr: 0 errors -> PASS
== Exp 2  adder: 1004 tests, 0 errors -> PASS
== Exp 3  PC = PC + 4: pc_inc: 0 errors -> PASS
== Exp 4  instruction memory: imem: 0 errors -> PASS
== Exp 5  instruction fetch: fetch: 0 errors -> PASS
== Exp 6  mux, sign extension, shift: 0 errors -> PASS
== Exp 7  register file: regfile: 0 errors -> PASS
== Exp 8  ALU: 16 vectors, 0 errors -> PASS
== Exp 9  data memory: dmem: 0 errors -> PASS
== Exp 10 register file + ALU: rtype_dp: 0 errors -> PASS
== Board top levels: boards: 0 errors -> PASS
```

---

## 📸 Hardware Evidence Catalog

All photos taken from the physical Terasic DE2-115 FPGA board are archived in `report_images/`:

- **Exp 1:**
  - [lab4_ex1_board_sw_000F.jpg](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_ex1_board_sw_000F.jpg) — Switch inputs set to `0x000F`.
  - [lab4_ex1_board_key0_press.jpg](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_ex1_board_key0_press.jpg) — Clock pulse triggered via `KEY0` loading `0x000F`.
  - [lab4_ex1_compilation_flow_summary.png](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_ex1_compilation_flow_summary.png) — Quartus flow summary.
  - [lab4_ex1_rtl_viewer.png](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_ex1_rtl_viewer.png) — Quartus RTL schematic for `lab4_e1_top`.
- **Exp 2:**
  - [lab4_e2_board_12_plus_36_eq_48.jpg](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e2_board_12_plus_36_eq_48.jpg) — Displaying $0x12 + 0x36 = 0x48$.
  - [lab4_e2_board_72_plus_36_eq_A8.jpg](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e2_board_72_plus_36_eq_A8.jpg) — Displaying $0x72 + 0x36 = 0xA8$.
  - [lab4_e2_flow_summary.png](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e2_flow_summary.png) — Quartus flow summary for `lab4_e2_top`.
  - [lab4_e2_rtl_viewer.png](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e2_rtl_viewer.png) — Quartus RTL schematic for `lab4_e2_top`.
- **Exp 3:**
  - [lab4_e3_board_0004_0008.jpg](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e3_board_0004_0008.jpg) — Current PC = `0x0004`, Next PC = `0x0008`.
  - [lab4_e3_board_0014_0018.jpg](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e3_board_0014_0018.jpg) — Current PC = `0x0014`, Next PC = `0x0018`.
  - [lab4_e3_rtl_viewer.png](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e3_rtl_viewer.png) — Quartus RTL schematic for `lab4_e3_top`.
- **Exp 4:**
  - [lab4_e4_board_word0_20080020.jpg](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e4_board_word0_20080020.jpg) — Word 0 displaying `20080020`.
  - [lab4_e4_board_word1_20090037.jpg](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e4_board_word1_20090037.jpg) — Word 1 displaying `20090037`.
  - [lab4_e4_flow_summary.png](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e4_flow_summary.png) — Quartus flow summary for `lab4_e4_top`.
  - [lab4_e4_rtl_viewer.png](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e4_rtl_viewer.png) — Quartus RTL schematic for `lab4_e4_top`.
- **Exp 5:**
  - [lab4_e5_board_pc0_instr_20080020.jpg](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e5_board_pc0_instr_20080020.jpg) — PC = 0 fetching instruction `20080020`.
  - [lab4_e5_board_pc4_instr_20090037.jpg](file:///C:/THIS%20PC/My%20PC/DSD/02_Labs/lab4/report_images/lab4_e5_board_pc4_instr_20090037.jpg) — PC = 4 fetching instruction `20090037`.

---
*Maintained by Nguyen Hong Hai Nguyen (`EEEEIU22093`) — EE063IU Digital System Design.*
