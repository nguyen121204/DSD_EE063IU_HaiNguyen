import os

brain = r'C:\Users\haing\.gemini\antigravity\brain\18470084-8621-4836-adfb-5c40b2d67d46'

# --- Ex 29: 3-to-8 Decoder ---
ex29_design = """`timescale 1ns/1ps

// ---------------- (1) Gate-level / structural model ----------------
module dec8_gate (input [2:0] sel, output [7:0] res);
  wire [2:0] n;
  not i0 (n[0], sel[0]);
  not i1 (n[1], sel[1]);
  not i2 (n[2], sel[2]);
  and a0 (res[0], n[2],   n[1],   n[0]);
  and a1 (res[1], n[2],   n[1],   sel[0]);
  and a2 (res[2], n[2],   sel[1], n[0]);
  and a3 (res[3], n[2],   sel[1], sel[0]);
  and a4 (res[4], sel[2], n[1],   n[0]);
  and a5 (res[5], sel[2], n[1],   sel[0]);
  and a6 (res[6], sel[2], sel[1], n[0]);
  and a7 (res[7], sel[2], sel[1], sel[0]);
endmodule

// ---------------- (2) Data-flow model ----------------
module dec8_dataflow (input [2:0] sel, output [7:0] res);
  assign res[0] = ~sel[2] & ~sel[1] & ~sel[0];
  assign res[1] = ~sel[2] & ~sel[1] &  sel[0];
  assign res[2] = ~sel[2] &  sel[1] & ~sel[0];
  assign res[3] = ~sel[2] &  sel[1] &  sel[0];
  assign res[4] =  sel[2] & ~sel[1] & ~sel[0];
  assign res[5] =  sel[2] & ~sel[1] &  sel[0];
  assign res[6] =  sel[2] &  sel[1] & ~sel[0];
  assign res[7] =  sel[2] &  sel[1] &  sel[0];
endmodule

// ---------------- (3) Behavioral model ----------------
module dec8_behav (input [2:0] sel, output reg [7:0] res);
  always @(sel)
  begin
    case (sel)
      3'b000  : res = 8'b00000001;
      3'b001  : res = 8'b00000010;
      3'b010  : res = 8'b00000100;
      3'b011  : res = 8'b00001000;
      3'b100  : res = 8'b00010000;
      3'b101  : res = 8'b00100000;
      3'b110  : res = 8'b01000000;
      default : res = 8'b10000000;
    endcase
  end
endmodule
"""

ex29_tb = """`timescale 1ns/1ps

module tb;
  reg  [2:0] sel;
  wire [7:0] res_gate, res_df, res_bh;
  integer    k, err = 0;
  integer    seed = 93;
  integer    student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";

  dec8_gate     u_gate (.sel(sel), .res(res_gate));
  dec8_dataflow u_df   (.sel(sel), .res(res_df));
  dec8_behav    u_bh   (.sel(sel), .res(res_bh));

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 29 | 3-to-8 Decoder");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    $display("  time | sel | res_gate res_df   res_bh   | check");
    for (k = 0; k < 8; k = k + 1) begin
      sel = k; #10;
      if (res_gate !== res_bh || res_df !== res_bh || res_bh !== (8'b1 << k))
        err = err + 1;
      $display("%t | %b | %b %b %b | %s", $time, sel, res_gate, res_df, res_bh,
               (res_gate === res_bh && res_df === res_bh) ? "OK" : "MISMATCH");
    end
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 29: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 29: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
"""

# --- Ex 30: 3-to-8 Decoder with Don't Cares ---
ex30_design = """`timescale 1ns/1ps

// ---------------- (1) Gate-level / structural model (minimised) -----
module dec8_dc_gate (input [2:0] sel, output [7:0] res);
  wire [2:0] n;
  not i0 (n[0], sel[0]);
  not i1 (n[1], sel[1]);
  not i2 (n[2], sel[2]);
  and a0 (res[0], n[2], n[1], n[0]);
  and a1 (res[1], n[2], n[1], sel[0]);
  and a2 (res[2], sel[1], n[0]);       // 010 (+110 don't care)
  and a3 (res[3], sel[1], sel[0]);     // 011 (+111 don't care)
  and a4 (res[4], sel[2], n[0]);       // 100 (+110 don't care)
  and a5 (res[5], sel[2], sel[0]);     // 101 (+111 don't care)
  buf b6 (res[6], 1'b0);
  buf b7 (res[7], 1'b0);
endmodule

// ---------------- (2) Data-flow model ----------------
module dec8_dc_dataflow (input [2:0] sel, output [7:0] res);
  assign res = (sel > 3'd5) ? 8'bxxxxxxxx : (8'b1 << sel);
endmodule

// ---------------- (3) Behavioral model ----------------
module dec8_dc_behav (input [2:0] sel, output reg [7:0] res);
  always @(sel) begin
    case (sel)
      3'b000  : res = 8'b00000001;
      3'b001  : res = 8'b00000010;
      3'b010  : res = 8'b00000100;
      3'b011  : res = 8'b00001000;
      3'b100  : res = 8'b00010000;
      3'b101  : res = 8'b00100000;
      default : res = 8'bxxxxxxxx;
    endcase
  end
endmodule
"""

ex30_tb = """`timescale 1ns/1ps

module tb;
  reg  [2:0] sel;
  wire [7:0] res_gate, res_df, res_bh;
  integer    k, err = 0;
  integer    seed = 93;
  integer    student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";

  dec8_dc_gate     u_gate (.sel(sel), .res(res_gate));
  dec8_dc_dataflow u_df   (.sel(sel), .res(res_df));
  dec8_dc_behav    u_bh   (.sel(sel), .res(res_bh));

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 30 | 3-to-8 Decoder with Don't Cares");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    $display("  time | sel | res_gate res_df   res_bh   | check");
    for (k = 0; k < 8; k = k + 1) begin
      sel = k; #10;
      if (k < 6) begin
        if (res_gate !== res_bh || res_df !== res_bh) err = err + 1;
        $display("%t | %b | %b %b %b | %s", $time, sel, res_gate, res_df, res_bh,
                 (res_gate === res_bh && res_df === res_bh) ? "OK" : "MISMATCH");
      end else
        $display("%t | %b | %b %b %b | don't care (ignored)", $time, sel,
                 res_gate, res_df, res_bh);
    end
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 30: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 30: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
"""

# --- Ex 31: 8-to-3 Priority Encoder ---
ex31_design = """`timescale 1ns/1ps

// ---------------- (1) Gate-level / structural model ----------------
module prio_enc_gate (input [7:0] sel, output [2:0] code);
  wire [7:0] n;
  wire t1_0, t1_1, t2_0, t2_1, t2_2, t2_3;
  not (n[0], sel[0]); not (n[1], sel[1]); not (n[2], sel[2]); not (n[3], sel[3]);
  not (n[4], sel[4]); not (n[5], sel[5]); not (n[6], sel[6]); not (n[7], sel[7]);

  // bit 0: sel[1]&~sel[0] | sel[3]&~sel[2]&~sel[1]&~sel[0] | ...
  wire b0_1, b0_3, b0_5, b0_7;
  and (b0_1, sel[1], n[0]);
  and (b0_3, sel[3], n[2], n[1], n[0]);
  and (b0_5, sel[5], n[4], n[3], n[2], n[1], n[0]);
  and (b0_7, sel[7], n[6], n[5], n[4], n[3], n[2], n[1], n[0]);
  or  (code[0], b0_1, b0_3, b0_5, b0_7);

  // bit 1: active at 2,3,6,7
  wire b1_2, b1_3, b1_6, b1_7;
  and (b1_2, sel[2], n[1], n[0]);
  and (b1_3, sel[3], n[1], n[0]);
  and (b1_6, sel[6], n[5], n[4], n[3], n[2], n[1], n[0]);
  and (b1_7, sel[7], n[5], n[4], n[3], n[2], n[1], n[0]);
  or  (code[1], b1_2, b1_3, b1_6, b1_7);

  // bit 2: active at 4,5,6,7
  wire b2_4, b2_5, b2_6, b2_7;
  and (b2_4, sel[4], n[3], n[2], n[1], n[0]);
  and (b2_5, sel[5], n[3], n[2], n[1], n[0]);
  and (b2_6, sel[6], n[3], n[2], n[1], n[0]);
  and (b2_7, sel[7], n[3], n[2], n[1], n[0]);
  or  (code[2], b2_4, b2_5, b2_6, b2_7);
endmodule

// ---------------- (2) Data-flow model ----------------
module prio_enc_dataflow (input [7:0] sel, output [2:0] code);
  assign code = sel[0] ? 3'b000 :
                sel[1] ? 3'b001 :
                sel[2] ? 3'b010 :
                sel[3] ? 3'b011 :
                sel[4] ? 3'b100 :
                sel[5] ? 3'b101 :
                sel[6] ? 3'b110 :
                sel[7] ? 3'b111 : 3'bxxx;
endmodule

// ---------------- (3) Behavioral model ----------------
module prio_enc_behav (input [7:0] sel, output reg [2:0] code);
  always @(sel)
  begin
    if (sel[0])
      code = 3'b000;
    else if (sel[1])
      code = 3'b001;
    else if (sel[2])
      code = 3'b010;
    else if (sel[3])
      code = 3'b011;
    else if (sel[4])
      code = 3'b100;
    else if (sel[5])
      code = 3'b101;
    else if (sel[6])
      code = 3'b110;
    else if (sel[7])
      code = 3'b111;
    else
      code = 3'bxxx;
  end
endmodule
"""

ex31_tb = """`timescale 1ns/1ps

module tb;
  reg  [7:0] sel = 8'hFF;
  wire [2:0] code_gate, code_df, code_bh;
  integer    k, err = 0, j;
  reg  [2:0] expected;
  integer    seed = 93;
  integer    student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";

  prio_enc_gate     u_gate (.sel(sel), .code(code_gate));
  prio_enc_dataflow u_df   (.sel(sel), .code(code_df));
  prio_enc_behav    u_bh   (.sel(sel), .code(code_bh));

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 31 | 8-to-3 Priority Encoder");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    for (k = 1; k < 256; k = k + 1) begin
      sel = k; #1;
      expected = 3'bxxx;
      for (j = 7; j >= 0; j = j - 1) if (sel[j]) expected = j;
      if (code_gate !== expected || code_df !== expected || code_bh !== expected)
        err = err + 1;
    end
    $display("Exhaustive check of 255 input values: %0d errors", err);
    $display("  time | sel      | gate df  bh  | check");
    for (k = 0; k < 8; k = k + 1) begin
      sel = 8'b1 << k; #10;
      $display("%t | %b | %0d    %0d   %0d   | %s", $time, sel, code_gate, code_df,
               code_bh, (code_gate === code_bh && code_df === code_bh) ? "OK" : "MISMATCH");
    end
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 31: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 31: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
"""

# --- Ex 32: Logical Shifter ---
ex32_design = """`timescale 1ns/1ps

module mux2_gate (input a, input b, input s, output y);
  wire sn, t0, t1;
  not (sn, s);
  and (t0, a, sn);
  and (t1, b, s);
  or  (y, t0, t1);
endmodule

module mux2_bus_gate #(parameter N = 8) (input [N-1:0] a, input [N-1:0] b, input s, output [N-1:0] y);
  genvar i;
  generate for (i = 0; i < N; i = i + 1) begin : bit_mux
    mux2_gate m (.a(a[i]), .b(b[i]), .s(s), .y(y[i]));
  end endgenerate
endmodule

// ---------------- (1) Gate-level / structural model ----------------
module lshift_gate (input [7:0] di, input [1:0] sel, output [7:0] so);
  wire [7:0] st1;
  mux2_bus_gate #(8) s1 (.a(di),  .b({di[6:0],  1'b0}),  .s(sel[0]), .y(st1));
  mux2_bus_gate #(8) s2 (.a(st1), .b({st1[5:0], 2'b00}), .s(sel[1]), .y(so));
endmodule

// ---------------- (2) Data-flow model ----------------
module lshift_dataflow (input [7:0] di, input [1:0] sel, output [7:0] so);
  wire [7:0] st1;
  assign st1 = sel[0] ? {di[6:0], 1'b0} : di;
  assign so  = sel[1] ? {st1[5:0], 2'b00} : st1;
endmodule

// ---------------- (3) Behavioral model ----------------
module lshift_behav (input [7:0] di, input [1:0] sel, output reg [7:0] so);
  always @(di or sel)
  begin
    case (sel)
      2'b00   : so = di;
      2'b01   : so = di << 1;
      2'b10   : so = di << 2;
      default : so = di << 3;
    endcase
  end
endmodule
"""

ex32_tb = """`timescale 1ns/1ps

module tb;
  reg  [7:0] di;
  reg  [1:0] sel;
  wire [7:0] so_gate, so_df, so_bh;
  integer    k, err = 0;
  integer    seed = 93;
  integer    student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";

  lshift_gate     u_gate (.di(di), .sel(sel), .so(so_gate));
  lshift_dataflow u_df   (.di(di), .sel(sel), .so(so_df));
  lshift_behav    u_bh   (.di(di), .sel(sel), .so(so_bh));

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 32 | 8-bit Logical Shifter");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    for (k = 0; k < 1024; k = k + 1) begin
      {di, sel} = k; #1;
      if (so_gate !== (di << sel) || so_df !== (di << sel) || so_bh !== (di << sel))
        err = err + 1;
    end
    $display("Exhaustive check of 1024 combinations: %0d errors", err);
    $display("  time | di       sel | so_gate  so_df    so_bh    | check");
    for (k = 0; k < 8; k = k + 1) begin
      di = (k < 4) ? 8'b1011_0111 : 8'b0000_0011; sel = k[1:0]; #10;
      $display("%t | %b %b  | %b %b %b | %s", $time, di, sel, so_gate, so_df, so_bh,
               (so_gate === so_bh && so_df === so_bh) ? "OK" : "MISMATCH");
    end
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 32: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 32: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
"""

pairs = [
    ("ex29", ex29_design, ex29_tb),
    ("ex30", ex30_design, ex30_tb),
    ("ex31", ex31_design, ex31_tb),
    ("ex32", ex32_design, ex32_tb)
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
print("Written all clean test files and student directories for Ex 29, 30, 31, 32.")
