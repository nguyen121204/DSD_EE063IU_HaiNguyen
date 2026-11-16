`timescale 1ns/1ps
module tb;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";
  reg         clk = 0;
  reg  [17:0] a = 0, b = 0;
  wire [35:0] m_gate, m_df, m_bh;
  reg  [35:0] expq [0:15];              // expected-result queue
  integer     cyc = 0, err = 0, checked = 0;

  mult_p2_gate     u_gate (.clk(clk), .a(a), .b(b), .mult(m_gate));
  mult_p2_dataflow u_df   (.clk(clk), .a(a), .b(b), .mult(m_df));
  mult_p2_behav    u_bh   (.clk(clk), .a(a), .b(b), .mult(m_bh));

  always #10 clk = ~clk;

  always @(posedge clk) begin
    expq[cyc % 16] <= a * b;           // value that must appear 5 cycles later
    cyc <= cyc + 1;
    #8;
    if (cyc > 5) begin
      checked = checked + 1;
      if (m_gate !== expq[(cyc - 5) % 16] || m_df !== m_bh || m_gate !== m_bh)
        err = err + 1;
    end
    if (cyc <= 14)
      $display("%t | cyc %2d | a=%5d b=%5d | mult gate=%11d df=%11d bh=%11d", $time,
               cyc, a, b, m_gate, m_df, m_bh);
  end

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 40 | 18x18 Pipelined Multiplier with Registered Output (mult_p2)");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    @(negedge clk) begin a = 3;      b = 5;      end
    @(negedge clk) begin a = 100;    b = 200;    end
    @(negedge clk) begin a = 1000;   b = 1000;   end
    @(negedge clk) begin a = 262143; b = 262143; end   // max 18-bit
    @(negedge clk) begin a = 12345;  b = 6789;   end
    @(negedge clk) begin a = 0;      b = 77;     end
    repeat (40) @(negedge clk) begin a = $random; b = $random; end
    repeat (6) @(negedge clk);
    $display("Checked %0d pipelined results (latency 5 clocks): %0d errors", checked, err);
    if (err == 0) $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 40: 0 mismatches -> PASS"); else $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 40: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
