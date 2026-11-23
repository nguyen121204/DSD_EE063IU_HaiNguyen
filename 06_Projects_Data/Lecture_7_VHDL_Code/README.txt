Lecture 7 - VHDL Language Programming Tutorial - code package
27 worked examples (combinational, sequential, FSM, memory/datapath), each with
three architectures (structural, dataflow, behavioral) of one entity.

examples/<id>/design.vhd           gate library + building blocks + entity + 3 architectures
examples/<id>/testbench.vhd        self-checking testbench (top entity: tb)
examples/<id>/ghdl_log.txt         simulation output (Errors = 0)
examples/<id>/verilog_equivalent.v the same circuit in Verilog (behavioral)
gates.vhd                          gate library on its own
language_demos/                    small programs used on the language slides (+ logs)

Run with GHDL (VHDL-2008):
  ghdl -a --std=08 design.vhd testbench.vhd
  ghdl -e --std=08 tb
  ghdl -r --std=08 tb --vcd=dump.vcd
EDA Playground: Testbench+Design = VHDL, simulator GHDL, options --std=08,
Top entity tb, testbench.vhd left, design.vhd right.

Verified: GHDL 4.1 (all testbenches Errors = 0); Verilog files checked with
Icarus Verilog 12 against independent reference models.
