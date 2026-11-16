// ============================================================================
//  DSD Lab 2 - Experiment 4 : Clock-enable (tick) generator, BCD counters,
//  MM:SS stopwatch.  ONE clock (CLOCK_50) for every flip-flop.
// ============================================================================

// ---------------------------------------------------------------------------
// tick_gen : one-clock-wide pulse every N clock cycles
//            N = 50_000_000 -> 1 Hz tick from the 50 MHz board clock
// ---------------------------------------------------------------------------
module tick_gen #(parameter integer N = 50_000_000)
  (input clk, input rst_n, output reg tick);
  localparam W = (N > 1) ? $clog2(N) : 1;
  reg [W-1:0] cnt;
  // TODO: Count 0..N-1; when cnt reaches N-1 reload 0 and make tick = 1 for exactly one
  //       clock.

endmodule

// ---------------------------------------------------------------------------
// bcd_counter : counts 0..MAX when en = 1, synchronous clear, carry out
//               co = 1 while the counter is at MAX and en = 1 (it will wrap)
// ---------------------------------------------------------------------------
module bcd_counter #(parameter [3:0] MAX = 4'd9)
  (input clk, input rst_n, input clr, input en,
   output reg [3:0] q, output co);
  // TODO: Async reset, synchronous clear, count with wrap-around at MAX; carry out co.

endmodule

// ---------------------------------------------------------------------------
// Top level: MM:SS stopwatch
//   SW[0]  = run (1) / stop (0)     KEY[0] = clear (press)    KEY[3] = reset
//   SW[17] = fast mode (x100) for testing the minute digits
//   HEX3 HEX2 = minutes 00..59      HEX1 HEX0 = seconds 00..59
//   HEX7..HEX4 = student ID         LEDG[0] = second tick indicator
// ---------------------------------------------------------------------------
module lab2_ex4 #(parameter integer CLK_HZ = 50_000_000,
                  parameter [15:0] STUDENT_ID = 16'h1234)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);

  wire clk   = CLOCK_50;
  wire rst_n = KEY[3];
  wire clr   = ~KEY[0];
  wire run   = SW[0];
  wire tick_1hz, tick_100hz, tick;
  wire [3:0] s0, s1, m0, m1;            // seconds ones/tens, minutes ones/tens
  wire c0, c1, c2, c3;
  reg  blink;

  tick_gen #(.N(CLK_HZ))       t1  (.clk(clk), .rst_n(rst_n), .tick(tick_1hz));
  tick_gen #(.N(CLK_HZ / 100)) t2  (.clk(clk), .rst_n(rst_n), .tick(tick_100hz));
  assign tick = SW[17] ? tick_100hz : tick_1hz;

  // TODO: Cascade four counters: seconds ones (MAX 9), seconds tens (MAX 5), minutes ones
  //       (MAX 9), minutes tens (MAX 5). en of each stage = co of the previous stage.


  always @(posedge clk or negedge rst_n)        // toggle once per counted second
    if (!rst_n)          blink <= 1'b0;
    else if (tick & run) blink <= ~blink;

  assign LEDR = {17'b0, run};
  assign LEDG = {8'b0, blink};
  hex7seg h0 (.hex(s0), .seg(HEX0));
  hex7seg h1 (.hex(s1), .seg(HEX1));
  hex7seg h2 (.hex(m0), .seg(HEX2));
  hex7seg h3 (.hex(m1), .seg(HEX3));
  hex7seg h4 (.hex(STUDENT_ID[3:0]),   .seg(HEX4));
  hex7seg h5 (.hex(STUDENT_ID[7:4]),   .seg(HEX5));
  hex7seg h6 (.hex(STUDENT_ID[11:8]),  .seg(HEX6));
  hex7seg h7 (.hex(STUDENT_ID[15:12]), .seg(HEX7));
endmodule
