# EE063IU — Digital System Design (Fall 2026)

- **Student:** Nguyễn Hồng Hải Nguyên (`EEEEIU22093`)
- **University:** International University — Vietnam National University, HCMC (School of Electrical Engineering)
- **Instructor:** Võ Minh Thành, M.Eng
- **FPGA Platform:** Terasic / Altera DE2-115 (`Cyclone IV E EP4CE115F29C7N`)

---

## Clean Repository Directory Map

```text
DSD/
├── 01_Lectures/                          # Course slides & reference Verilog/VHDL lectures
├── 02_Labs/                              # ALL 7/7 FPGA Labs (Code, Media, Manuals, Reports)
│   ├── 00_Shared_Resources/              # DE2_115_pin_assignments.csv, de2_lib.v, Practical Guides
│   ├── Lab1_Combinational_Logic/         # 7/7 EDA Playground + DE2-115 Adder (3+5=8) + Report PDF
│   ├── Lab2_Arithmetic_Sequential/       # 5/5 EDA Playground + 4/4 DE2-115 photos + Report PDF
│   ├── Lab3_FSM_Memory/                  # 5/5 EDA Playground + 5/5 DE2-115 photos + Report PDF
│   │   └── Homework_53_Exercises/        # 53 gate-level exercises (58/58 EDA PASS) + Report + ZIP
│   ├── Lab4_CPU_Building_Blocks/         # 10/10 DE2-115 photos (Session 1 & 2) + 12/12 sim + Report PDF
│   ├── Lab5_SingleCycle_MIPS/            # Single-Cycle MIPS (50.59 MHz, memfile PASS & fib) + Report PDF
│   ├── Lab6_MultiCycle_MIPS/             # Multi-Cycle MIPS (12-state FSM, 62 cycles, DE2-115) + Report PDF
│   └── Lab7_Pipelined_MIPS/              # 5-Stage Pipelined MIPS (Hazard Unit, 25 cycles, DE2-115) + Report PDF
├── 03_HW_Exercises/                      # HW1, HW2, HW3, HW4, HW5, Midterm HW, HW4B/6/7/8
├── 04_Exams_Notes/                       # Exam prep & notes
├── 05_Textbooks_References/              # Harris & Harris DDCA, Verilog HDL references
├── 06_Projects_Data/
│   └── Midterm_Project_Topic7/           # Async FIFO & CDC with APB4 Status (668 LEs, 88.9 MHz, SignalTap II, D1 & Final Report)
└── DSD_Nhat_Ky_Va_Tien_Do.md             # Chronological engineering log (append-only)
```

---

## Hardware Verification Summary (Altera DE2-115)

| Lab / Project | Architecture | Quartus LEs / Regs | Hardware Proof | Report |
|---|---|---|---|---|
| **Lab 1** | Combinational Logic & 4-bit RCA | 8 LEs / 0 Regs | `3 + 5 = 8` + ID Card | `Lab1_Combinational_Logic/` |
| **Lab 2** | 7-Seg, ALU, Stopwatch, LFSR | 30–229 LEs | ID `2093`, ALU, `00:21`, LFSR | `Lab2_Arithmetic_Sequential/` |
| **Lab 3** | FSM (`1011`, Traffic), ROM, RAM | 30–272 LEs | All 5/5 experiments + `22093` ROM | `Lab3_FSM_Memory/` |
| **Lab 4** | MIPS CPU Building Blocks (Exp 1–10) | 49–2,147 LEs | All 10/10 experiments on DE2-115 | `Lab4_CPU_Building_Blocks/` |
| **Lab 5** | Single-Cycle MIPS CPU (`50.59 MHz`) | 5,645 LEs / 3,206 Regs | `memfile PASS 0007` & `fib 0015` | `Lab5_SingleCycle_MIPS/` |
| **Lab 6** | Multi-Cycle MIPS CPU (62 cycles) | 5,016 LEs / 3,521 Regs | `DONE`, `Mem[84]=0007`, `$7=0007` | `Lab6_MultiCycle_MIPS/` |
| **Lab 7** | 5-Stage Pipelined MIPS (25 cycles) | 4,584 LEs / 2,972 Regs | `DONE + FlushD`, `Mem[84]=0007`, `$7=0007` | `Lab7_Pipelined_MIPS/` |
| **Midterm T7** | Async FIFO + CDC + APB4 (`88.9 MHz`) | 668 LEs / 356 Regs / 512 M9K | 3 board cases + Dual SignalTap II | `06_Projects_Data/Midterm_Project_Topic7/` |
