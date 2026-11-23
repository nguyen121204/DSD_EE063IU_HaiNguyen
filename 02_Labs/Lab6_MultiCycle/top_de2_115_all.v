`timescale 1ns/1ps

// ==================== top_de2_115.v ====================
// top_de2_115: LAB 11 top level for the Terasic DE2-115 (Cyclone IV E, 50 MHz)
//   KEY[0] = reset, KEY[1] = step (active low), SW[9] = run,
//   SW[7:5] = sel, SW[4:0] = addr; HEX7..HEX0 show all 32 bits of the value
//   LEDR[3:0] = FSM state, LEDR[7] = CPU clock, LEDR[8] = MemWrite, LEDR[9] = done
module top_de2_115 (input         CLOCK_50,
                    input  [1:0]  KEY,            // push buttons, active low
                    /* verilator lint_off UNUSEDSIGNAL */
                    input  [17:0] SW,             // SW[17:10] and SW[8] not used
                    /* verilator lint_on UNUSEDSIGNAL */
                    output [17:0] LEDR,
                    output [6:0]  HEX0, HEX1, HEX2, HEX3,
                    output [6:0]  HEX4, HEX5, HEX6, HEX7);
  wire [31:0] value;
  wire [3:0]  state;
  wire        mw, done, cclk;
  // the keys are active low: invert them before the debouncers of cpu_board
  cpu_board #(.DIV(23), .DB(19)) board (CLOCK_50, ~KEY[0], ~KEY[1], SW[9],
                                        SW[7:5], SW[4:0],
                                        value, state, mw, done, cclk);
  // eight digits, each driven directly (no multiplexing); HEX0 = lowest digit
  hex7seg h0 (value[3:0],   HEX0);
  hex7seg h1 (value[7:4],   HEX1);
  hex7seg h2 (value[11:8],  HEX2);
  hex7seg h3 (value[15:12], HEX3);
  hex7seg h4 (value[19:16], HEX4);
  hex7seg h5 (value[23:20], HEX5);
  hex7seg h6 (value[27:24], HEX6);
  hex7seg h7 (value[31:28], HEX7);
  assign LEDR = {8'b0, done, mw, cclk, 3'b0, state};
endmodule


// ==================== cpu_board.v ====================
// cpu_board: board-independent part of LAB 11 - the multicycle CPU on an FPGA kit
//   clocking : run = 0 -> one CPU clock per press of the STEP button
//              run = 1 -> slow automatic clock (board clock / 2^(DIV+1))
//   display  : sel chooses the 32-bit value shown on the seven-segment digits
//     000 PC   001 IR   010 ALUOut   011 R[addr]   100 Mem[addr*4]
//     101 cycle counter   110 Adr   111 WriteData
//   done     : set when the program writes 7 to address 84 (the Lecture 9 test)
module cpu_board #(parameter DIV = 23, parameter DB = 19, parameter MEMFILE = "memfile.dat")
                 (input         clk,              // board clock
                  input         btn_reset, btn_step,
                  input         run,
                  input  [2:0]  sel,
                  input  [4:0]  addr,
                  output [31:0] value,            // value to display
                  output [3:0]  state,
                  output        memwrite_led, done_led, cpu_clk_led);
  /* verilator lint_off SYNCASYNCNET */
  wire        reset, step, cpu_clk;            // reset: debounced, used as async reset of the CPU
  /* verilator lint_on SYNCASYNCNET */
  reg  [DIV:0] div = 0;
  wire [31:0] adr, writedata, readdata, pc, instr, aluout, regval, memval;
  wire        memwrite;
  reg  [31:0] cycles;
  reg         done;
  debounce #(DB) dbr (clk, btn_reset, reset);
  debounce #(DB) dbs (clk, btn_step,  step);
  always @(posedge clk) div <= div + 1'b1;
  assign cpu_clk = run ? div[DIV] : step;          // NOTE: a generated clock (see manual)
  mips_dbg cpu (cpu_clk, reset, adr, writedata, memwrite, readdata,
                addr, pc, instr, aluout, regval, state);
  mem_dbg #(MEMFILE) memory (cpu_clk, memwrite, adr, writedata, readdata, {1'b0, addr}, memval);
  always @(posedge cpu_clk or posedge reset)
    if (reset) begin cycles <= 0; done <= 0; end
    else begin
      cycles <= cycles + 1;
      if (memwrite && adr == 84 && writedata == 7) done <= 1;
    end
  reg [31:0] v;
  always @(*)
    case (sel)
      3'd0: v = pc;       3'd1: v = instr;   3'd2: v = aluout;   3'd3: v = regval;
      3'd4: v = memval;   3'd5: v = cycles;  3'd6: v = adr;      default: v = writedata;
    endcase
  assign value = v;
  assign memwrite_led = memwrite;  assign done_led = done;  assign cpu_clk_led = cpu_clk;
endmodule


// ==================== mips_dbg.v ====================
// mips_dbg: the multicycle MIPS with debug outputs (LAB 11)
//   = maindec + aludec + PCEn logic (the controller) + datapath_dbg
module mips_dbg (input         clk, reset,
                 output [31:0] adr, writedata,
                 output        memwrite,
                 input  [31:0] readdata,
                 input  [4:0]  dbg_ra,
                 output [31:0] dbg_pc, dbg_instr, dbg_aluout, dbg_rd,
                 output [3:0]  dbg_state);
  wire       zero, pcen, pcwrite, branch, irwrite, regwrite;
  wire       alusrca, iord, memtoreg, regdst;
  wire [1:0] alusrcb, pcsrc, aluop;
  wire [2:0] alucontrol;
  wire [5:0] op, funct;
  maindec md (clk, reset, op, pcwrite, memwrite, irwrite, regwrite,
              alusrca, branch, iord, memtoreg, regdst,
              alusrcb, pcsrc, aluop, dbg_state);
  aludec  ad (funct, aluop, alucontrol);
  assign pcen = pcwrite | (branch & zero);
  datapath_dbg dp (clk, reset, pcen, irwrite, regwrite,
                   alusrca, iord, memtoreg, regdst, alusrcb, pcsrc, alucontrol,
                   op, funct, zero, adr, writedata, readdata,
                   dbg_ra, dbg_pc, dbg_instr, dbg_aluout, dbg_rd);
endmodule


// ==================== datapath_dbg.v ====================
module datapath_dbg (input         clk, reset,
                     input         pcen, irwrite, regwrite,
                     input         alusrca, iord, memtoreg, regdst,
                     input  [1:0]  alusrcb, pcsrc,
                     input  [2:0]  alucontrol,
                     output [5:0]  op, funct,
                     output        zero,
                     output [31:0] adr, writedata,
                     input  [31:0] readdata,
                     input  [4:0]  dbg_ra,
                     output [31:0] dbg_pc, dbg_instr, dbg_aluout, dbg_rd);
  wire [4:0]  writereg;
  wire [31:0] pcnext, pc, instr, data, srca, srcb;
  wire [31:0] a, aluresult, aluout;
  wire [31:0] signimm, signimmsh;
  wire [31:0] wd3, rd1, rd2;

  assign op         = instr[31:26];
  assign funct      = instr[5:0];
  assign dbg_pc     = pc;
  assign dbg_instr  = instr;
  assign dbg_aluout = aluout;

  flopenr #(32) pcreg     (clk, reset, pcen, pcnext, pc);
  mux2    #(32) adrmux    (pc, aluout, iord, adr);
  flopenr #(32) instrreg  (clk, reset, irwrite, readdata, instr);
  flopr   #(32) datareg   (clk, reset, readdata, data);

  mux2    #(5)  regdstmux (instr[20:16], instr[15:11], regdst, writereg);
  mux2    #(32) wdmux     (aluout, data, memtoreg, wd3);
  regfile_dbg   rf        (clk, regwrite, instr[25:21], instr[20:16],
                           writereg, wd3, rd1, rd2, dbg_ra, dbg_rd);
  signext       se        (instr[15:0], signimm);
  sl2           immsh     (signimm, signimmsh);
  flopr   #(32) areg      (clk, reset, rd1, a);
  flopr   #(32) breg      (clk, reset, rd2, writedata);

  mux2    #(32) srcamux   (pc, a, alusrca, srca);
  mux4    #(32) srcbmux   (writedata, 32'd4, signimm, signimmsh, alusrcb, srcb);
  alu           alu       (srca, srcb, alucontrol, aluresult, zero);
  flopr   #(32) alureg    (clk, reset, aluresult, aluout);
  mux3    #(32) pcmux     (aluresult, aluout,
                           {pc[31:28], instr[25:0], 2'b00}, pcsrc, pcnext);
endmodule


// ==================== maindec.v ====================
// maindec: main controller of the multicycle MIPS = a Moore FSM
//   state register + next-state logic (op) + output logic (state only)
module maindec (input            clk, reset,
                input      [5:0] op,
                output           pcwrite, memwrite, irwrite, regwrite,
                output           alusrca, branch, iord, memtoreg, regdst,
                output     [1:0] alusrcb, pcsrc,
                output     [1:0] aluop,
                output reg [3:0] state);
  // state encoding
  parameter FETCH   = 4'd0;   // S0  IR <- Mem[PC], PC <- PC + 4
  parameter DECODE  = 4'd1;   // S1  A, B <- R[rs], R[rt]; ALUOut <- BTA
  parameter MEMADR  = 4'd2;   // S2  ALUOut <- A + SignImm
  parameter MEMRD   = 4'd3;   // S3  Data <- Mem[ALUOut]
  parameter MEMWB   = 4'd4;   // S4  R[rt] <- Data
  parameter MEMWR   = 4'd5;   // S5  Mem[ALUOut] <- B
  parameter RTYPEEX = 4'd6;   // S6  ALUOut <- A op B
  parameter RTYPEWB = 4'd7;   // S7  R[rd] <- ALUOut
  parameter BEQEX   = 4'd8;   // S8  if (A == B) PC <- ALUOut
  parameter ADDIEX  = 4'd9;   // S9  ALUOut <- A + SignImm
  parameter ADDIWB  = 4'd10;  // S10 R[rt] <- ALUOut
  parameter JEX     = 4'd11;  // S11 PC <- {PC[31:28], addr, 00}
  // opcodes
  parameter LW = 6'b100011, SW = 6'b101011, RTYPE = 6'b000000;
  parameter BEQ = 6'b000100, ADDI = 6'b001000, J = 6'b000010;
 
  reg [3:0]  nextstate;
  reg [14:0] controls;
 
  // 1) state register
  always @(posedge clk or posedge reset)
    if (reset) state <= FETCH;
    else       state <= nextstate;
 
  // 2) next-state logic
  always @(*)
    case (state)
      FETCH:   nextstate = DECODE;
      DECODE:  case (op)
                 LW:      nextstate = MEMADR;
                 SW:      nextstate = MEMADR;
                 RTYPE:   nextstate = RTYPEEX;
                 BEQ:     nextstate = BEQEX;
                 ADDI:    nextstate = ADDIEX;
                 J:       nextstate = JEX;
                 default: nextstate = 4'bx;     // illegal opcode
               endcase
      MEMADR:  nextstate = (op == LW) ? MEMRD : MEMWR;
      MEMRD:   nextstate = MEMWB;
      MEMWB:   nextstate = FETCH;
      MEMWR:   nextstate = FETCH;
      RTYPEEX: nextstate = RTYPEWB;
      RTYPEWB: nextstate = FETCH;
      BEQEX:   nextstate = FETCH;
      ADDIEX:  nextstate = ADDIWB;
      ADDIWB:  nextstate = FETCH;
      JEX:     nextstate = FETCH;
      default: nextstate = 4'bx;
    endcase
 
  // 3) output logic (Moore: depends on the state only)
  assign {pcwrite, memwrite, irwrite, regwrite, alusrca, branch, iord,
          memtoreg, regdst, alusrcb, pcsrc, aluop} = controls;
  always @(*)
    case (state)                 // pmirabimr  bb pp aa
      FETCH:   controls = 15'b101000000_01_00_00;
      DECODE:  controls = 15'b000000000_11_00_00;
      MEMADR:  controls = 15'b000010000_10_00_00;
      MEMRD:   controls = 15'b000000100_00_00_00;
      MEMWB:   controls = 15'b000100010_00_00_00;
      MEMWR:   controls = 15'b010000100_00_00_00;
      RTYPEEX: controls = 15'b000010000_00_00_10;
      RTYPEWB: controls = 15'b000100001_00_00_00;
      BEQEX:   controls = 15'b000011000_00_01_01;
      ADDIEX:  controls = 15'b000010000_10_00_00;
      ADDIWB:  controls = 15'b000100000_00_00_00;
      JEX:     controls = 15'b100000000_00_10_00;
      default: controls = 15'bx;
    endcase
endmodule


// ==================== aludec.v ====================
// aludec: ALU decoder - ALUOp from the main FSM + funct -> alucontrol
//   aluop = 00 : add (PC+4, branch target, lw, sw, addi)
//   aluop = 01 : subtract (beq)      aluop = 1x : look at funct (R-type)
module aludec (input      [5:0] funct,
               input      [1:0] aluop,
               output reg [2:0] alucontrol);
  always @(*)
    case (aluop)
      2'b00: alucontrol = 3'b010;            // add
      2'b01: alucontrol = 3'b110;            // sub
      default: case (funct)                  // R-type
        6'b100000: alucontrol = 3'b010;      // add
        6'b100010: alucontrol = 3'b110;      // sub
        6'b100100: alucontrol = 3'b000;      // and
        6'b100101: alucontrol = 3'b001;      // or
        6'b101010: alucontrol = 3'b111;      // slt
        default:   alucontrol = 3'bxxx;      // unknown funct
      endcase
    endcase
endmodule


// ==================== alu.v ====================
// alu: 32-bit ALU (same as Lecture 9)
//   alucontrol | operation        | used by
//      000     | a AND b          | and
//      001     | a OR  b          | or
//      010     | a + b            | add, addi, lw, sw, PC+4, branch target
//      110     | a - b            | sub, beq
//      111     | slt (a < b)?1:0  | slt   (signed compare)
module alu (input      [31:0] a, b,
            input      [2:0]  alucontrol,
            output reg [31:0] result,
            output            zero);
  wire [31:0] bb  = alucontrol[2] ? ~b : b;          // invert b for sub, slt
  wire [31:0] sum = a + bb + {31'b0, alucontrol[2]}; // a + ~b + 1 = a - b
  wire        ovf = (a[31] ^ b[31]) & (a[31] ^ sum[31]); // overflow of a - b
  always @(*)
    case (alucontrol[1:0])
      2'b00: result = a & bb;
      2'b01: result = a | bb;
      2'b10: result = sum;
      2'b11: result = {31'b0, sum[31] ^ ovf};        // sign of (a - b), corrected
    endcase
  assign zero = (result == 32'b0);
endmodule


// ==================== regfile_dbg.v ====================
module regfile_dbg (input         clk,
                    input         we3,
                    input  [4:0]  ra1, ra2, wa3,
                    input  [31:0] wd3,
                    output [31:0] rd1, rd2,
                    input  [4:0]  ra3,
                    output [31:0] rd3);
  reg [31:0] rf [31:0];
  always @(posedge clk)
    if (we3) rf[wa3] <= wd3;
  assign rd1 = (ra1 != 0) ? rf[ra1] : 32'b0;
  assign rd2 = (ra2 != 0) ? rf[ra2] : 32'b0;
  assign rd3 = (ra3 != 0) ? rf[ra3] : 32'b0;
endmodule


// ==================== mem_dbg.v ====================
module mem_dbg #(parameter MEMFILE = "memfile.dat")
               (input         clk, we,
                input  [31:0] a,
                input  [31:0] wd,
                output [31:0] rd,
                input  [5:0]  a2,
                output [31:0] rd2);
  reg [31:0] RAM [0:63];
  initial $readmemh(MEMFILE, RAM);
  assign rd  = RAM[a[7:2]];
  assign rd2 = RAM[a2];
  always @(posedge clk)
    if (we) RAM[a[7:2]] <= wd;
endmodule


// ==================== flopr.v ====================
// flopr: WIDTH-bit register with asynchronous reset (A, B, Data, ALUOut)
module flopr #(parameter WIDTH = 32)
             (input                  clk, reset,
              input      [WIDTH-1:0] d,
              output reg [WIDTH-1:0] q);
  always @(posedge clk or posedge reset)
    if (reset) q <= 0;
    else       q <= d;
endmodule


// ==================== flopenr.v ====================
// flopenr: WIDTH-bit register with asynchronous reset and ENABLE
//   reset = 1        -> q = 0 (immediately)
//   en = 1 at clk ^  -> q = d
//   en = 0           -> q holds its value   (used for PC and IR)
module flopenr #(parameter WIDTH = 32)
               (input                  clk, reset, en,
                input      [WIDTH-1:0] d,
                output reg [WIDTH-1:0] q);
  always @(posedge clk or posedge reset)
    if (reset)   q <= 0;
    else if (en) q <= d;
endmodule


// ==================== mux2.v ====================
// mux2: 2-to-1 multiplexer, WIDTH bits
//   s = 0 -> y = d0,   s = 1 -> y = d1
module mux2 #(parameter WIDTH = 32)
            (input  [WIDTH-1:0] d0, d1,
             input              s,
             output [WIDTH-1:0] y);
  assign y = s ? d1 : d0;
endmodule


// ==================== mux3.v ====================
// mux3: 3-to-1 multiplexer, WIDTH bits (PCSrc)
//   s = 00 -> d0,  01 -> d1,  1x -> d2
module mux3 #(parameter WIDTH = 32)
            (input  [WIDTH-1:0] d0, d1, d2,
             input  [1:0]       s,
             output [WIDTH-1:0] y);
  assign y = s[1] ? d2 : (s[0] ? d1 : d0);
endmodule


// ==================== mux4.v ====================
// mux4: 4-to-1 multiplexer, WIDTH bits (ALUSrcB)
//   s = 00 -> d0,  01 -> d1,  10 -> d2,  11 -> d3
module mux4 #(parameter WIDTH = 32)
            (input      [WIDTH-1:0] d0, d1, d2, d3,
             input      [1:0]       s,
             output reg [WIDTH-1:0] y);
  always @(*)
    case (s)
      2'b00: y = d0;
      2'b01: y = d1;
      2'b10: y = d2;
      2'b11: y = d3;
    endcase
endmodule


// ==================== sl2.v ====================
// signext: 16-bit immediate -> 32 bits, copies the sign bit a[15]
module signext (input  [15:0] a,
                output [31:0] y);
  assign y = {{16{a[15]}}, a};
endmodule
 
// sl2: shift left by 2 (multiply by 4) - word offset -> byte offset
module sl2 (/* verilator lint_off UNUSEDSIGNAL */
            input  [31:0] a,          // a[31:30] are shifted out
            /* verilator lint_on UNUSEDSIGNAL */
            output [31:0] y);
  assign y = {a[29:0], 2'b00};
endmodule


// ==================== hex7seg.v ====================
// hex7seg: hexadecimal digit -> seven segments, ACTIVE LOW (0 = segment on)
//   seg = {g, f, e, d, c, b, a}
module hex7seg (input      [3:0] x,
                output reg [6:0] seg);
  always @(*)
    case (x)
      4'h0: seg = 7'b1000000;  4'h1: seg = 7'b1111001;
      4'h2: seg = 7'b0100100;  4'h3: seg = 7'b0110000;
      4'h4: seg = 7'b0011001;  4'h5: seg = 7'b0010010;
      4'h6: seg = 7'b0000010;  4'h7: seg = 7'b1111000;
      4'h8: seg = 7'b0000000;  4'h9: seg = 7'b0010000;
      4'hA: seg = 7'b0001000;  4'hB: seg = 7'b0000011;
      4'hC: seg = 7'b1000110;  4'hD: seg = 7'b0100001;
      4'hE: seg = 7'b0000110;  default: seg = 7'b0001110;   // F
    endcase
endmodule


// ==================== debounce.v ====================
// debounce: synchronise a push button and accept a new level only when it has
//   been stable for 2^N board clocks (N = 19 -> about 10 ms at 50 MHz)
module debounce #(parameter N = 19)
                (input  clk, btn,
                 output reg q = 0);
  reg [1:0]   sync = 0;                  // 2-flip-flop synchroniser
  reg [N-1:0] cnt  = 0;
  always @(posedge clk) begin
    sync <= {sync[0], btn};
    if (sync[1] == q) cnt <= 0;          // input equals output: nothing to do
    else begin
      cnt <= cnt + 1'b1;
      if (&cnt) q <= sync[1];            // stable long enough: take it
    end
  end
endmodule

