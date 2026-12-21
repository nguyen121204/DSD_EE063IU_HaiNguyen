# Digital System Design Laboratory (EE063IU / EE117IU) — DE2-115 FPGA

**Student:** Nguyen Hong Hai Nguyen (`EEEEIU22093`)  
**Instructor:** Vo Minh Thanh, M.Eng — School of Electrical Engineering, HCMIU (VNU-HCMC)  
**Target Kit:** Terasic DE2-115 (Cyclone IV E `EP4CE115F29C7`, `CLOCK_50 = 50 MHz`)

---

## Repository Structure (`02_Labs/` — All 8/8 Labs Complete)

```text
02_Labs/
├── 00_Shared_Resources/          # DE2-115 pin assignments & shared library
├── Lab1_Combinational_Logic/     # Basic Gates, HA/FA, 4-bit RCA, MUX (DE2-115 + Report)
├── Lab2_Arithmetic_Sequential/   # 7-Seg MSSV 2093, 4-bit ALU, Stopwatch, LFSR (DE2-115 + Report)
├── Lab3_FSM_Memory/              # Sync/Edge, Moore/Mealy 1011, Traffic Light, ROM, RAM + Lab 3 HW
├── Lab4_CPU_Building_Blocks/     # 10 MIPS CPU Building Blocks (DE2-115 + Report)
├── Lab5_SingleCycle_MIPS/        # Single-Cycle MIPS CPU (memfile PASS & Fibonacci, DE2-115 + Report)
├── Lab6_MultiCycle_MIPS/         # Multi-Cycle MIPS CPU (12-state Moore FSM, 62 cycles, DE2-115 + Report)
├── Lab7_Pipelined_MIPS/          # 5-Stage Pipelined MIPS + Hazard Unit (25 cycles, DE2-115 + Report)
└── Lab8_Pipelined_RISCV/         # 5-Stage Pipelined RISC-V RV32I + Hazard Unit (DE2-115 + Report)
```

---

## Hardware Verification Summary (Terasic DE2-115)

| Lab | Topic | Quartus Resources (EP4CE115) | Live DE2-115 Result |
|---|---|---|---|
| **Lab 1** | Combinational Logic & 4-bit RCA | `8 LEs` | `3 + 5 = 8` (`LEDG[3]` lit) |
| **Lab 2** | 7-Seg, 4-bit ALU (`Z/C/V/N`), Stopwatch, LFSR | `30 – 229 LEs` | `2093`, `3+5=8 (N,V=1)`, `MM:SS`, Knight Rider |
| **Lab 3** | Sync/Edge, `1011` FSM, Traffic Light, ROM, RAM | `30 – 272 LEs` | `1011` Moore/Mealy, `dS d LAb3`, RAM REC/PLAY |
| **Lab 4** | 10 MIPS Building Blocks (`PC` to `R-Type`) | `81 – 2,147 LEs` | All 10/10 blocks verified on DE2-115 |
| **Lab 5** | Single-Cycle MIPS (`memfile` & `fib`) | `5,645 LEs`, `50.59 MHz` | `PASS (Mem[84]=7)` & `Fibonacci = 0x15 (21)` |
| **Lab 6** | Multi-Cycle MIPS (12-State Moore FSM) | `5,016 LEs`, `3,521 Regs` | `62 cycles (CPI=3.875)`, `DONE`, `Mem[84]=7` |
| **Lab 7** | 5-Stage Pipelined MIPS + Hazard Unit | `4,584 LEs`, `0 mem bits` | `25 cycles`, `DONE`, `Mem[84]=7`, `R[7]=7` |
| **Lab 8** | 5-Stage Pipelined RISC-V (`RV32I`) + Hazard Unit | `5,681 LEs`, `3,580 Regs` | `DONE (LEDR9/LEDG8)`, `PCF=0058`, `Mem[100]=0x19 (25)` |
