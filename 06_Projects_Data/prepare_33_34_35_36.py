import os

brain = r'C:\Users\haing\.gemini\antigravity\brain\18470084-8621-4836-adfb-5c40b2d67d46'

cells_adder = """`timescale 1ns/1ps

module ha_gate (input a, input b, output s, output c);
  xor (s, a, b);
  and (c, a, b);
endmodule

module fa_gate (input a, input b, input ci, output s, output co);
  wire s1, c1, c2;
  ha_gate h1 (.a(a), .b(b), .s(s1), .c(c1));
  ha_gate h2 (.a(s1), .b(ci), .s(s), .c(c2));
  or (co, c1, c2);
endmodule

module add_rca_gate #(parameter N = 8) (input [N-1:0] a, input [N-1:0] b, input ci, output [N-1:0] s, output co);
  wire [N:0] c;
  assign c[0] = ci;
  assign co = c[N];
  genvar i;
  generate for (i = 0; i < N; i = i + 1) begin : stage
    fa_gate f (.a(a[i]), .b(b[i]), .ci(c[i]), .s(s[i]), .co(c[i+1]));
  end endgenerate
endmodule
"""

# --- Ex 33: Adder with Carry In ---
ex33_design = cells_adder + """
// ---------------- (1) Gate-level / structural model ----------------
module add_ci_gate (input [7:0] a, input [7:0] b, input ci, output [7:0] sum);
  wire co_unused;
  add_rca_gate #(8) rca (.a(a), .b(b), .ci(ci), .s(sum), .co(co_unused));
endmodule

// ---------------- (2) Data-flow model ----------------
module add_ci_dataflow (input [7:0] a, input [7:0] b, input ci, output [7:0] sum);
  assign sum = a + b + ci;
endmodule

// ---------------- (3) Behavioral model ----------------
module add_ci_behav (input [7:0] a, input [7:0] b, input ci, output reg [7:0] sum);
  always @*
    sum = a + b + ci;
endmodule
"""

ex33_tb = """`timescale 1ns/1ps

module tb;
  reg  [7:0] a, b;
  reg        ci;
  wire [7:0] s_gate, s_df, s_bh;
  reg  [7:0] expected;
  integer k, err = 0;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";

  add_ci_gate     u_gate (.a(a), .b(b), .ci(ci), .sum(s_gate));
  add_ci_dataflow u_df   (.a(a), .b(b), .ci(ci), .sum(s_df));
  add_ci_behav    u_bh   (.a(a), .b(b), .ci(ci), .sum(s_bh));

  task show(input [8*16:1] note);
    $display("%t | %3d + %3d + %b | %3d %3d %3d %s",
             $time, a, b, ci, s_gate, s_df, s_bh, note);
  endtask

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 33 | 8-bit Adder with Carry In");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    for (k = 0; k < 500; k = k + 1) begin
      {a, b, ci} = $random;
      #1;
      expected = a + b + ci;
      if (s_gate !== expected || s_df !== expected || s_bh !== expected) err = err + 1;
    end
    $display("Checked 500 vectors: %0d errors", err);
    $display("  time |   a +   b + ci | gate df  bh");
    a = 25;  b = 17; ci = 0;   #10 show("");
    ci = 1;                    #10 show("");
    a = 200; b = 100; ci = 0;  #10 show("(300 mod 256)");
    a = 255; b = 0;  ci = 1;   #10 show("(carry lost)");
    a = 127; b = 128; ci = 0;  #10 show("");
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 33: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 33: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
"""

# --- Ex 34: Adder with Carry Out ---
ex34_design = cells_adder + """
// ---------------- (1) Gate-level / structural model ----------------
module add_co_gate (input [7:0] a, input [7:0] b, output [7:0] sum, output co);
  add_rca_gate #(8) rca (.a(a), .b(b), .ci(1'b0), .s(sum), .co(co));
endmodule

// ---------------- (2) Data-flow model ----------------
module add_co_dataflow (input [7:0] a, input [7:0] b, output [7:0] sum, output co);
  wire [8:0] tmp;
  assign tmp = a + b;
  assign sum = tmp[7:0];
  assign co  = tmp[8];
endmodule

// ---------------- (3) Behavioral model ----------------
module add_co_behav (input [7:0] a, input [7:0] b, output reg [7:0] sum, output reg co);
  always @*
    {co, sum} = a + b;
endmodule
"""

ex34_tb = """`timescale 1ns/1ps

module tb;
  reg  [7:0] a, b;
  wire [7:0] s_gate, s_df, s_bh;
  wire       c_gate, c_df, c_bh;
  reg  [8:0] expected;
  integer k, err = 0;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";

  add_co_gate     u_gate (.a(a), .b(b), .sum(s_gate), .co(c_gate));
  add_co_dataflow u_df   (.a(a), .b(b), .sum(s_df),   .co(c_df));
  add_co_behav    u_bh   (.a(a), .b(b), .sum(s_bh),   .co(c_bh));

  task show(input [8*16:1] note);
    $display("%t | %3d + %3d | co,sum: gate=%b,%3d df=%b,%3d bh=%b,%3d %s",
             $time, a, b, c_gate, s_gate, c_df, s_df, c_bh, s_bh, note);
  endtask

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 34 | 8-bit Adder with Carry Out");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    for (k = 0; k < 500; k = k + 1) begin
      {a, b} = $random;
      #1;
      expected = a + b;
      if ({c_gate, s_gate} !== expected ||
          {c_df, s_df} !== expected ||
          {c_bh, s_bh} !== expected) err = err + 1;
    end
    $display("Checked 500 vectors: %0d errors", err);
    $display("  time |   a +   b | 9-bit result");
    a = 200; b = 100; #10 show("");
    a = 127; b = 128; #10 show("");
    a = 10;  b = 20;  #10 show("");
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 34: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 34: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
"""

# --- Ex 35: Adder with Carry In and Carry Out ---
ex35_design = cells_adder + """
// ---------------- (1) Gate-level / structural model ----------------
module add_cico_gate (input [7:0] a, input [7:0] b, input ci,
                      output [7:0] sum, output co);
  add_rca_gate #(8) rca (.a(a), .b(b), .ci(ci), .s(sum), .co(co));
endmodule

// ---------------- (2) Data-flow model ----------------
module add_cico_dataflow (input [7:0] a, input [7:0] b, input ci,
                          output [7:0] sum, output co);
  wire [8:0] tmp;
  assign tmp = a + b + ci;
  assign sum = tmp[7:0];
  assign co  = tmp[8];
endmodule

// ---------------- (3) Behavioral model ----------------
module add_cico_behav (input [7:0] a, input [7:0] b, input ci,
                       output reg [7:0] sum, output reg co);
  always @*
    {co, sum} = a + b + ci;
endmodule
"""

ex35_tb = """`timescale 1ns/1ps

module tb;
  reg  [7:0] a, b;
  reg        ci;
  wire [7:0] s_gate, s_df, s_bh;
  wire       c_gate, c_df, c_bh;
  reg  [8:0] expected;
  integer k, err = 0;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";

  add_cico_gate     u_gate (.a(a), .b(b), .ci(ci), .sum(s_gate), .co(c_gate));
  add_cico_dataflow u_df   (.a(a), .b(b), .ci(ci), .sum(s_df),   .co(c_df));
  add_cico_behav    u_bh   (.a(a), .b(b), .ci(ci), .sum(s_bh),   .co(c_bh));

  task show(input [8*16:1] note);
    $display("%t | %3d + %3d + %b | {co,sum} gate=%3d df=%3d bh=%3d %s",
             $time, a, b, ci, {c_gate, s_gate}, {c_df, s_df}, {c_bh, s_bh}, note);
  endtask

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 35 | 8-bit Adder with Carry In and Carry Out");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    for (k = 0; k < 500; k = k + 1) begin
      {a, b, ci} = $random;
      #1;
      expected = a + b + ci;
      if ({c_gate, s_gate} !== expected ||
          {c_df, s_df} !== expected ||
          {c_bh, s_bh} !== expected) err = err + 1;
    end
    $display("Checked 500 vectors: %0d errors", err);
    $display("  time |   a +   b + ci | 9-bit result");
    a = 255; b = 255; ci = 1;  #10 show("");
    a = 128; b = 127; ci = 1;  #10 show("");
    a = 10;  b = 20;  ci = 1;  #10 show("");
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 35: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 35: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
"""

# --- Ex 36: Adder/Subtractor ---
ex36_design = cells_adder + """
// ---------------- (1) Gate-level / structural model ----------------
module addsub_gate (input [7:0] a, input [7:0] b, input oper, output [7:0] res);
  wire [7:0] bx;
  wire       co;
  genvar i;
  generate for (i = 0; i < 8; i = i + 1) begin : inv
    xor x (bx[i], b[i], oper);
  end endgenerate
  add_rca_gate #(8) rca (.a(a), .b(bx), .ci(oper), .s(res), .co(co));
endmodule

// ---------------- (2) Data-flow model ----------------
module addsub_dataflow (input [7:0] a, input [7:0] b, input oper, output [7:0] res);
  assign res = a + (b ^ {8{oper}}) + oper;
endmodule

// ---------------- (3) Behavioral model ----------------
module addsub_behav (input [7:0] a, input [7:0] b, input oper, output reg [7:0] res);
  always @(a or b or oper)
  begin
    if (oper == 1'b0)
      res = a + b;
    else
      res = a - b;
  end
endmodule
"""

ex36_tb = """`timescale 1ns/1ps

module tb;
  reg  [7:0] a, b;
  reg        oper;
  wire [7:0] r_gate, r_df, r_bh;
  reg  [7:0] expected;
  integer k, err = 0;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";

  addsub_gate     u_gate (.a(a), .b(b), .oper(oper), .res(r_gate));
  addsub_dataflow u_df   (.a(a), .b(b), .oper(oper), .res(r_df));
  addsub_behav    u_bh   (.a(a), .b(b), .oper(oper), .res(r_bh));

  task show(input [8*16:1] note);
    $display("%t | %3d %s %3d | gate=%3d df=%3d bh=%3d %s",
             $time, a, oper ? "-" : "+", b, r_gate, r_df, r_bh, note);
  endtask

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 36 | 8-bit Adder/Subtractor");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    for (k = 0; k < 500; k = k + 1) begin
      {a, b, oper} = $random;
      #1;
      expected = oper ? a - b : a + b;
      if (r_gate !== expected || r_df !== expected || r_bh !== expected) err = err + 1;
    end
    $display("Checked 500 vectors: %0d errors", err);
    $display("  time | operation | results");
    a = 100; b = 30; oper = 0; #10 show("");
    oper = 1;                  #10 show("");
    a = 10; b = 20;            #10 show("(= -10 mod 256)");
    oper = 0;                  #10 show("");
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 36: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 36: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
"""

pairs = [
    ("ex33", ex33_design, ex33_tb),
    ("ex34", ex34_design, ex34_tb),
    ("ex35", ex35_design, ex35_tb),
    ("ex36", ex36_design, ex36_tb)
]

for ex, d, t in pairs:
    test_dir = rf"C:\THIS PC\My PC\DSD\HW5_{ex}_test"
    student_dir = rf"C:\THIS PC\My PC\DSD\HW5_{ex}_NguyenHongHaiNguyen_EEEEIU22093"
    for dpath in [test_dir, student_dir]:
        os.makedirs(dpath, exist_ok=True)
        with open(os.path.join(dpath, "design.sv"), "w", encoding="utf-8") as f:
            f.write(d.strip() + "\n")
        with open(os.path.join(dpath, "testbench.sv"), "w", encoding="utf-8") as f:
            f.write(t.strip() + "\n")
print("Written all clean test files and student directories for Ex 33, 34, 35, 36.")
