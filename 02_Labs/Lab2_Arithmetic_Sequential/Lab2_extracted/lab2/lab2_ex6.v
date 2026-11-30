// ============================================================================
//  DSD Lab 2 - Experiment 6 : mixed-language design
//  Verilog top level + VHDL counters (bcd_counter_vhd).  Quartus compiles both
//  languages in one project: add bcd_counter_vhd.vhd to the project files.
//  Function = Experiment 4 stopwatch, now counting MM:SS with VHDL counters.
// ============================================================================
module lab2_ex6 #(parameter integer CLK_HZ = 50_000_000,
                  parameter [15:0] STUDENT_ID = 16'h1234)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire clk = CLOCK_50, rst_n = KEY[3], clr = ~KEY[0], run = SW[0];
  wire tick_1hz, tick_100hz, tick;
  wire [3:0] s0, s1, m0, m1;
  wire c0, c1, c2, c3;

  tick_gen #(.N(CLK_HZ))       t1 (.clk(clk), .rst_n(rst_n), .tick(tick_1hz));
  tick_gen #(.N(CLK_HZ / 100)) t2 (.clk(clk), .rst_n(rst_n), .tick(tick_100hz));
  assign tick = SW[17] ? tick_100hz : tick_1hz;

  // A VHDL entity is instantiated exactly like a Verilog module;
  // the VHDL generic MAX is set with #( ).
  // TODO: Instantiate four bcd_counter_vhd counters (MAX 9, 5, 9, 5) in a cascade, as in
  //       Experiment 4.


  assign LEDR = {17'b0, run};
  assign LEDG = 9'b0;
  hex7seg h0 (.hex(s0), .seg(HEX0));
  hex7seg h1 (.hex(s1), .seg(HEX1));
  hex7seg h2 (.hex(m0), .seg(HEX2));
  hex7seg h3 (.hex(m1), .seg(HEX3));
  hex7seg h4 (.hex(STUDENT_ID[3:0]),   .seg(HEX4));
  hex7seg h5 (.hex(STUDENT_ID[7:4]),   .seg(HEX5));
  hex7seg h6 (.hex(STUDENT_ID[11:8]),  .seg(HEX6));
  hex7seg h7 (.hex(STUDENT_ID[15:12]), .seg(HEX7));
endmodule
