import os

# --- Ex 26 ---
ex26_design = """`timescale 1ns/1ps

// ---------------- (1) Gate-level / structural model ----------------
module mux4_if_gate (
  input  a, input b, input c, input d,
  input  [1:0] s,
  output o
);
  wire s0n, s1n, t0, t1, t2, t3;
  not  n0 (s0n, s[0]);
  not  n1 (s1n, s[1]);
  and  g0 (t0, s1n, s0n, a);           // s = 00 -> a
  and  g1 (t1, s1n, s[0], b);          // s = 01 -> b
  and  g2 (t2, s[1], s0n, c);          // s = 10 -> c
  and  g3 (t3, s[1], s[0], d);         // s = 11 -> d
  or   g4 (o, t0, t1, t2, t3);
endmodule

// ---------------- (2) Data-flow model ----------------
module mux4_if_dataflow (
  input  a, input b, input c, input d,
  input  [1:0] s,
  output o
);
  assign o = (~s[1] & ~s[0] & a) | (~s[1] & s[0] & b) |
             ( s[1] & ~s[0] & c) | ( s[1] & s[0] & d);
endmodule

// ---------------- (3) Behavioral model ----------------
module mux4_if_behav (
  input  a, input b, input c, input d,
  input  [1:0] s,
  output reg o
);
  always @(a or b or c or d or s)
  begin
    if (s == 2'b00)
      o = a;
    else if (s == 2'b01)
      o = b;
    else if (s == 2'b10)
      o = c;
    else
      o = d;
  end
endmodule
"""

ex26_tb = """`timescale 1ns/1ps

module tb;
  reg        a, b, c, d;
  reg  [1:0] s;
  wire       o_gate, o_df, o_bh;
  integer    k, err = 0;
  reg        expected;
  integer    seed = 93;
  integer    student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";

  mux4_if_gate     u_gate (.a(a), .b(b), .c(c), .d(d), .s(s), .o(o_gate));
  mux4_if_dataflow u_df   (.a(a), .b(b), .c(c), .d(d), .s(s), .o(o_df));
  mux4_if_behav    u_bh   (.a(a), .b(b), .c(c), .d(d), .s(s), .o(o_bh));

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 26 | 4-to-1 MUX Using if statement");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    $display("  time | d c b a | s  | o_gate o_df o_bh | expected | check");
    for (k = 0; k < 64; k = k + 1) begin
      {d, c, b, a, s} = k; #5;
      expected = (s == 0) ? a : (s == 1) ? b : (s == 2) ? c : d;
      if (o_gate !== expected || o_df !== expected || o_bh !== expected)
        err = err + 1;
      if ({d, c, b, a} == 4'b0110 || {d, c, b, a} == 4'b1001)
        $display("%t | %b %b %b %b | %b |   %b     %b    %b   |    %b     | %s",
                 $time, d, c, b, a, s, o_gate, o_df, o_bh, expected,
                 (o_gate === expected && o_df === expected && o_bh === expected) ? "OK" : "ERROR");
    end
    $display("Checked 64 combinations.");
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 26: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 26: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
"""

# --- Ex 27 ---
ex27_design = """`timescale 1ns/1ps

// 2-to-1 MUX gate level
module mux2_gate (input a, input b, input s, output y);
  wire sn, t0, t1;
  not (sn, s);
  and (t0, a, sn);
  and (t1, b, s);
  or  (y, t0, t1);
endmodule

// ---------------- (1) Gate-level / structural model ----------------
module mux4_case_gate (
  input  a, input b, input c, input d,
  input  [1:0] s,
  output o
);
  wire lo, hi;
  mux2_gate m0 (.a(a),  .b(b),  .s(s[0]), .y(lo));   // s0 selects in pair
  mux2_gate m1 (.a(c),  .b(d),  .s(s[0]), .y(hi));
  mux2_gate m2 (.a(lo), .b(hi), .s(s[1]), .y(o));    // s1 selects pair
endmodule

// ---------------- (2) Data-flow model ----------------
module mux4_case_dataflow (
  input  a, input b, input c, input d,
  input  [1:0] s,
  output o
);
  assign o = s[1] ? (s[0] ? d : c) : (s[0] ? b : a);
endmodule

// ---------------- (3) Behavioral model ----------------
module mux4_case_behav (
  input  a, input b, input c, input d,
  input  [1:0] s,
  output reg o
);
  always @(a or b or c or d or s)
  begin
    case (s)
      2'b00   : o = a;
      2'b01   : o = b;
      2'b10   : o = c;
      default : o = d;
    endcase
  end
endmodule
"""

ex27_tb = """`timescale 1ns/1ps

module tb;
  reg        a, b, c, d;
  reg  [1:0] s;
  wire       o_gate, o_df, o_bh;
  integer    k, err = 0;
  reg        expected;
  integer    seed = 93;
  integer    student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";

  mux4_case_gate     u_gate (.a(a), .b(b), .c(c), .d(d), .s(s), .o(o_gate));
  mux4_case_dataflow u_df   (.a(a), .b(b), .c(c), .d(d), .s(s), .o(o_df));
  mux4_case_behav    u_bh   (.a(a), .b(b), .c(c), .d(d), .s(s), .o(o_bh));

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 27 | 4-to-1 MUX Using case statement");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    $display("  time | d c b a | s  | o_gate o_df o_bh | expected | check");
    for (k = 0; k < 64; k = k + 1) begin
      {d, c, b, a, s} = k; #5;
      expected = (s == 0) ? a : (s == 1) ? b : (s == 2) ? c : d;
      if (o_gate !== expected || o_df !== expected || o_bh !== expected)
        err = err + 1;
      if ({d, c, b, a} == 4'b0110 || {d, c, b, a} == 4'b1001)
        $display("%t | %b %b %b %b | %b |   %b     %b    %b   |    %b     | %s",
                 $time, d, c, b, a, s, o_gate, o_df, o_bh, expected,
                 (o_gate === expected && o_df === expected && o_bh === expected) ? "OK" : "ERROR");
    end
    $display("Checked 64 combinations.");
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 27: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 27: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
"""

# --- Ex 28 ---
ex28_design = """`timescale 1ns/1ps

// 2-to-1 MUX gate level
module mux2_gate (input a, input b, input s, output y);
  wire sn, t0, t1;
  not (sn, s);
  and (t0, a, sn);
  and (t1, b, s);
  or  (y, t0, t1);
endmodule

// D-Latch with gate
module dlatch_sr_gate (input g, input d, input set, input rst, output q, output qn);
  wire dn, set_n, rst_n, s_g, r_g;
  not (dn, d);
  not (set_n, set);
  not (rst_n, rst);
  nand #1 (s_g, d, g);
  nand #1 (r_g, dn, g);
  nand #1 (q,  s_g, qn, rst_n);
  nand #1 (qn, r_g, q,  set_n);
endmodule

// ---------------- (1) Gate-level / structural model ----------------
module mux3_latch_gate (
  input  a, input b, input c, input d,
  input  [1:0] s,
  output o
);
  wire m01, mx, en, qn;
  mux2_gate u0 (.a(a),   .b(b), .s(s[0]), .y(m01));  // s1 = 0: a or b
  mux2_gate u1 (.a(m01), .b(c), .s(s[1]), .y(mx));   // s1 = 1: c
  nand      ge (en, s[1], s[0]);                     // G = ~(s1 & s0)
  dlatch_sr_gate L (.g(en), .d(mx), .set(1'b0), .rst(1'b0), .q(o), .qn(qn));
endmodule

// ---------------- (2) Data-flow model ----------------
module mux3_latch_dataflow (
  input  a, input b, input c, input d,
  input  [1:0] s,
  output o
);
  assign o = (s == 2'b00) ? a :
             (s == 2'b01) ? b :
             (s == 2'b10) ? c : o;           // s = 11: keep value (latch)
endmodule

// ---------------- (3) Behavioral model ----------------
module mux3_latch_behav (
  input  a, input b, input c, input d,
  input  [1:0] s,
  output reg o
);
  always @(a or b or c or d or s)
  begin
    if (s == 2'b00)
      o = a;
    else if (s == 2'b01)
      o = b;
    else if (s == 2'b10)
      o = c;
  end
endmodule
"""

ex28_tb = """`timescale 1ns/1ps

module tb;
  reg        a = 1, b = 1, c = 1, d = 1;
  reg  [1:0] s = 2'b11;
  wire       o_gate, o_df, o_bh;
  integer    err = 0;
  integer    seed = 93;
  integer    student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";

  mux3_latch_gate     u_gate (.a(a), .b(b), .c(c), .d(d), .s(s), .o(o_gate));
  mux3_latch_dataflow u_df   (.a(a), .b(b), .c(c), .d(d), .s(s), .o(o_df));
  mux3_latch_behav    u_bh   (.a(a), .b(b), .c(c), .d(d), .s(s), .o(o_bh));

  task step(input [1:0] sv, input av, input bv, input cv, input [8*14:1] note);
    begin
      s = sv; a = av; b = bv; c = cv; #10;
      if (o_gate !== o_bh || o_df !== o_bh) err = err + 1;
      $display("%t | s=%b a=%b b=%b c=%b | o_gate=%b o_df=%b o_bh=%b | %s | %s",
               $time, s, a, b, c, o_gate, o_df, o_bh, note,
               (o_gate === o_bh && o_df === o_bh) ? "OK" : "MISMATCH");
    end
  endtask

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 28 | 3-to-1 MUX with Latch (Incomplete if)");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    $display("  time | s    a b c | o: gate df bh | note           | check");
    step(2'b00, 0,1,1, "select a      ");
    step(2'b01, 0,1,0, "select b      ");
    step(2'b10, 0,1,0, "select c      ");
    step(2'b11, 0,1,0, "hold (latch)  ");     // 10 -> 11 : latch closes
    step(2'b11, 1,0,1, "still hold    ");     // inputs change, o keeps 0
    step(2'b00, 1,0,1, "select a      ");
    step(2'b10, 1,0,1, "select c      ");
    step(2'b11, 0,0,0, "hold (latch)  ");     // keeps 1
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 28: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 28: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
"""

pairs = [
    ("HW5_ex26_test", ex26_design, ex26_tb),
    ("HW5_ex27_test", ex27_design, ex27_tb),
    ("HW5_ex28_test", ex28_design, ex28_tb)
]

for folder, d, t in pairs:
    path = os.path.join(r"C:\THIS PC\My PC\DSD", folder)
    os.makedirs(path, exist_ok=True)
    with open(os.path.join(path, "design.sv"), "w", encoding="utf-8") as f:
        f.write(d.strip() + "\n")
    with open(os.path.join(path, "testbench.sv"), "w", encoding="utf-8") as f:
        f.write(t.strip() + "\n")
print("Written all clean test files for Ex 26, 27, 28.")
