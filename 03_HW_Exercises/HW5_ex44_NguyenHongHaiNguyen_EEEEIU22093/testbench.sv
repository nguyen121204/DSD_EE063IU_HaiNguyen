`timescale 1ns/1ps
module tb;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";
  reg         clk = 0;
  reg  [7:0]  a = 0, b = 0, c = 0;
  wire [15:0] r_gate, r_df, r_bh;
  integer     err = 0;

  multadd_gate     u_gate (.clk(clk), .a(a), .b(b), .c(c), .res(r_gate));
  multadd_dataflow u_df   (.clk(clk), .a(a), .b(b), .c(c), .res(r_df));
  multadd_behav    u_bh   (.clk(clk), .a(a), .b(b), .c(c), .res(r_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      if (r_gate !== r_bh || r_df !== r_bh) err = err + 1;
      $display("%t | %s | a=%3d b=%3d c=%3d | a_reg2=%3d b_reg2=%3d | res gate=%5d df=%5d bh=%5d | %s",
               $time, why, a, b, c, u_bh.a_reg2, u_bh.b_reg2, r_gate, r_df, r_bh,
               (r_gate === r_bh && r_df === r_bh) ? "OK" : "MISMATCH");
    end
  endtask

  always @(posedge clk) begin #8; check(" clk "); end

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 44 | 8-bit Multiplier-Adder with Pipeline");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    @(negedge clk) begin a = 10;  b = 20;  c = 5;  end
    @(negedge clk) begin a = 255; b = 255; end
    @(negedge clk) begin a = 3;   b = 4;   end
    @(negedge clk) begin a = 0;   b = 0;   end
    #4 c = 255; #3 check("c-chg");        // c is combinational: res changes now
    @(negedge clk) c = 1;
    repeat (3) @(negedge clk);
    if (err == 0) $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 44: 0 mismatches -> PASS"); else $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 44: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
