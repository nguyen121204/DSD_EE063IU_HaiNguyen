`timescale 1ns/1ps
// ============================================================================
// DSD Lab 7 - Exercise 13: 5-Stage Pipelined MIPS Processor on Altera DE2-115
//   KEY[0] = Reset (active low)
//   KEY[1] = Step 1 CPU cycle (active low, when SW[9] = 0)
//   SW[9]  = Run mode (0 = step, 1 = automatic ~3 Hz clock)
//   SW[7:5]= Display selector on HEX7..HEX0 (all 32 bits):
//              000 = PCF         001 = InstrD      010 = ALUOutM     011 = R[addr]
//              100 = Mem[addr*4] 101 = cycles      110 = DataAdrM    111 = WriteDataM
//   SW[4:0]= addr (register number 0..31 or memory word 0..31; word 21 = addr 84)
//   LEDR[0]= StallD, LEDR[1]= FlushE, LEDR[2]= FlushD, LEDR[3]= ForwardAD|ForwardBD
//   LEDR[7]= CPU clock, LEDR[8]= MemWrite, LEDR[9]= DONE (wrote 7 to Mem[84])
//   LEDG[1:0]= ForwardAE, LEDG[3:2]= ForwardBE, LEDG[8]= DONE (green indicator)
// ============================================================================
module top_de2_115 (input         CLOCK_50,
                    input  [3:0]  KEY,
                    input  [17:0] SW,
                    output [17:0] LEDR,
                    output [8:0]  LEDG,
                    output [6:0]  HEX0, HEX1, HEX2, HEX3,
                    output [6:0]  HEX4, HEX5, HEX6, HEX7);
  wire [31:0] value;
  wire [7:0]  hz;
  wire        mw, done, cclk;

  cpu_board #(.DIV(23), .DB(19), .MEMFILE("mipstest.hex")) board (
    .clk          (CLOCK_50),
    .btn_reset    (~KEY[0]),
    .btn_step     (~KEY[1]),
    .run          (SW[9]),
    .sel          (SW[7:5]),
    .addr         (SW[4:0]),
    .value        (value),
    .hz           (hz),
    .memwrite_led (mw),
    .done_led     (done),
    .cpu_clk_led  (cclk)
  );

  hex7seg h0 (value[3:0],   HEX0);
  hex7seg h1 (value[7:4],   HEX1);
  hex7seg h2 (value[11:8],  HEX2);
  hex7seg h3 (value[15:12], HEX3);
  hex7seg h4 (value[19:16], HEX4);
  hex7seg h5 (value[23:20], HEX5);
  hex7seg h6 (value[27:24], HEX6);
  hex7seg h7 (value[31:28], HEX7);

  // hz = {ForwardAD|ForwardBD, ForwardBE[1:0], ForwardAE[1:0], FlushD, FlushE, StallD}
  assign LEDR = {8'b0, done, mw, cclk, 3'b0, hz[7], hz[2:0]};
  assign LEDG = {done, 4'b0, hz[6:5], hz[4:3]};
endmodule
