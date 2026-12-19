`timescale 1ns/1ps
// top_de2_115: Lab 8 Pipelined RISC-V on Terasic DE2-115 (EP4CE115F29C7, 50 MHz)
//   KEY[0] = reset, KEY[1] = step (active low), SW[9] = run, SW[7:5] = sel, SW[4:0] = addr
//   HEX7..HEX0 = 32-bit selected value
//   LEDR[0] Stall, LEDR[1] FlushD, LEDR[2] FlushE, LEDR[7] CPU clock, LEDR[8] MemWrite, LEDR[9] done
//   LEDG[1:0] ForwardAE, LEDG[3:2] ForwardBE, LEDG[8] done
module top_de2_115 (input         CLOCK_50,
                    input  [3:0]  KEY,
                    input  [17:0] SW,
                    output [17:0] LEDR,
                    output [8:0]  LEDG,
                    output [6:0]  HEX0, HEX1, HEX2, HEX3,
                    output [6:0]  HEX4, HEX5, HEX6, HEX7);
  wire [31:0] value;
  wire [6:0]  hz;
  wire        mw, done, cclk;
  cpu_board #(.DIV(23), .DB(19), .MEMFILE("riscvtest64.txt"))
    board (CLOCK_50, ~KEY[0], ~KEY[1], SW[9], SW[7:5], SW[4:0], value, hz, mw, done, cclk);
  hex7seg h0 (value[3:0],   HEX0);
  hex7seg h1 (value[7:4],   HEX1);
  hex7seg h2 (value[11:8],  HEX2);
  hex7seg h3 (value[15:12], HEX3);
  hex7seg h4 (value[19:16], HEX4);
  hex7seg h5 (value[23:20], HEX5);
  hex7seg h6 (value[27:24], HEX6);
  hex7seg h7 (value[31:28], HEX7);
  assign LEDR = {8'b0, done, mw, cclk, 4'b0, hz[2], hz[1], hz[0]};
  assign LEDG = {done, 4'b0, hz[6:3]};
endmodule