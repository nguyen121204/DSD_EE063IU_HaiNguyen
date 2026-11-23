Lecture 6 - Combinational and Sequential Circuit Design with Verilog and VHDL
Code package: 22 exercises, each written in Verilog AND VHDL, three models each.

Verilog/<exercise>/  design.sv (_str, _df, _beh modules), testbench.sv, icarus_log.txt
VHDL/<exercise>/     design.vhd (gates.vhd library + one entity with
                     structural / dataflow / behavioral architectures),
                     testbench.vhd, ghdl_log.txt
VHDL/gates.vhd       gate library on its own (already at the top of every design.vhd)

EDA Playground
  Verilog: Icarus Verilog 12, testbench.sv LEFT, design.sv RIGHT.
  VHDL:    GHDL, compile/run options: --std=08, Top entity: tb,
           testbench.vhd LEFT, design.vhd RIGHT.

Offline:  iverilog -g2012 design.sv testbench.sv && vvp a.out
          ghdl -a --std=08 design.vhd testbench.vhd && ghdl -r --std=08 tb
Every testbench was run with Icarus Verilog 12 and GHDL 4.1 (VHDL-2008) and reports Errors = 0.
