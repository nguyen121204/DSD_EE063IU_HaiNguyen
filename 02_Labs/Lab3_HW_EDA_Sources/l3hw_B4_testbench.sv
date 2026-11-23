// Testbench for exercise B4 (sub_top) - applies the input vectors, prints the truth table and dumps a VCD
// Compare every printed row and the waveform with the expected truth table in the homework.
`timescale 1ns/1ps
module tb_B4;
  reg  a, b, bin;
  wire hd;
  wire hb;
  wire fd;
  wire fb;
  integer i, errors;
  // ---- instructor self-check
  reg [31:0] r_hd;
  reg [31:0] r_hb;
  reg [31:0] r_fd;
  reg [31:0] r_fb;
  // ----
  sub_top dut (.a(a), .b(b), .bin(bin), .hd(hd), .hb(hb), .fd(fd), .fb(fb));

  task show; begin
    $display("%6t  %b  %b  %b  |  %b  %b  %b  %b", $time, a, b, bin, hd, hb, fd, fb);
  end endtask
  // ---- instructor self-check
  task check; begin
    r_hd = a^b;
    r_hb = ~a&b;
    r_fd = a^b^bin;
    r_fb = (~a&b)|(~a&bin)|(b&bin);
    if ((hd !== r_hd[0:0]) || (hb !== r_hb[0:0]) || (fd !== r_fd[0:0]) || (fb !== r_fb[0:0])) begin errors = errors + 1;
      $display("MISMATCH at %0t", $time); end
  end endtask
  // ----

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb_B4);
    $timeformat(-9, 0, " ns", 7);         // print times in ns
    errors = 0;
    $display("Exercise %s - student: Nguyen Hong Hai Nguyen, ID: EEEEIU22093", "B4");   // TODO: personalize
    $display("  time  a  b  bin  |  hd  hb  fd  fb");
    for (i = 0; i < 8; i = i + 1) begin
      {a, b, bin} = i; #10; show;
      // ---- instructor self-check
      check;
      // ----
    end
    // ---- instructor self-check
    $display("AUTOCHECK B4: %0d mismatches -> %s", errors, errors ? "FAIL" : "PASS");
    // ----
    $finish;
  end
endmodule
