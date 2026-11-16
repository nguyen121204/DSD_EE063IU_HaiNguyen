import subprocess, os

os.chdir(r'C:\THIS PC\My PC\DSD\HW5_ex05_test')
vlog = r'C:\intelFPGA\20.1\modelsim_ase\win32aloem\vlog.exe'
vsim = r'C:\intelFPGA\20.1\modelsim_ase\win32aloem\vsim.exe'

ds_code = """`timescale 1ns/1ps

module dff_sr_gate (input clk, input d, input set, input rst,
                    output q, output qn);
  wire pre_n, clr_n, n1, n2, n3, n4;
  not #1 (pre_n, set);
  not #1 (clr_n, rst);
  nand #1 g1 (n1, pre_n, n4, n2);
  nand #1 g2 (n2, n1, clr_n, clk);
  nand #1 g3 (n3, n2, clk, n4);
  nand #1 g4 (n4, n3, clr_n, d);
  nand #1 g5 (q,  pre_n, n2, qn);
  nand #1 g6 (qn, q, n3, clr_n);
endmodule

module dff_gate (input clk, input d, output q);
  wire qn;
  dff_sr_gate u (.clk(clk), .d(d), .set(1'b0), .rst(1'b0), .q(q), .qn(qn));
endmodule

module reg_gate #(parameter N = 8) (input clk, input [N-1:0] d, output [N-1:0] q);
  genvar i;
  generate for (i = 0; i < N; i = i + 1) begin : bit_
    dff_gate ff (.clk(clk), .d(d[i]), .q(q[i]));
  end endgenerate
endmodule

// ---------------- (1) Gate-level / structural model ----------------
module cnt_sload_gate (input clk, input sload, output [3:0] q);
  wire [3:0] inc, d;
  wire t2, t3, sl_n;
  not g0 (inc[0], q[0]);
  xor g1 (inc[1], q[1], q[0]);
  and a2 (t2, q[1], q[0]);
  xor g2 (inc[2], q[2], t2);
  and a3 (t3, t2, q[2]);
  xor g3 (inc[3], q[3], t3);
  not n  (sl_n, sload);
  and k0 (d[0], sl_n, inc[0]);         // K0 = 0
  or  k1 (d[1], sload, inc[1]);        // K1 = 1
  and k2 (d[2], sl_n, inc[2]);         // K2 = 0
  or  k3 (d[3], sload, inc[3]);        // K3 = 1
  reg_gate #(4) r (.clk(clk), .d(d), .q(q));
endmodule

// ---------------- (2) Data-flow model ----------------
module cnt_sload_dataflow (input clk, input sload, output [3:0] q);
  wire [3:0] d, m;
  assign d = sload ? 4'b1010 : q + 4'd1;
  assign m = ~clk ? d : m;
  assign q =  clk ? m : q;
endmodule

// ---------------- (3) Behavioral model ----------------
module cnt_sload_behav (input clk, input sload, output [3:0] q);
  reg [3:0] tmp;
  always @(posedge clk)
  begin
    if (sload)
      tmp <= 4'b1010;
    else
      tmp <= tmp + 1'b1;
  end
  assign q = tmp;
endmodule
"""

tb_code = """`timescale 1ns/1ps
module tb;
  reg clk = 0, sload = 1;
  wire [3:0] q_gate, q_df, q_bh;
  integer err = 0;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";

  cnt_sload_gate     u_gate (.clk(clk), .sload(sload), .q(q_gate));
  cnt_sload_dataflow u_df   (.clk(clk), .sload(sload), .q(q_df));
  cnt_sload_behav    u_bh   (.clk(clk), .sload(sload), .q(q_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      if (q_gate !== q_bh || q_df !== q_bh) err = err + 1;
      $display("%t | %s sload=%b | q_gate=%2d q_df=%2d q_bh=%2d | %s", $time, why, sload,
               q_gate, q_df, q_bh, (q_gate === q_bh && q_df === q_bh) ? "OK" : "MISMATCH");
    end
  endtask

  always @(posedge clk) begin #8; check(" clk "); end

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd");
    $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 12 | 4-bit Up Counter with sync load constant");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    $display("  time | event sload | gate / dataflow / behavioral | check");
    @(negedge clk);
    sload = 0;             // Q = 10 after first edge
    repeat (8) begin
      @(negedge clk);      // 11..15, 0, 1, 2
    end
    sload = 1;             // reload constant
    @(negedge clk);
    sload = 0;
    repeat (3) begin
      @(negedge clk);
    end
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 12: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 12: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
"""

with open('ex12_ds.sv', 'w') as f: f.write(ds_code)
with open('ex12_tb.sv', 'w') as f: f.write(tb_code)

subprocess.run([vlog, 'ex12_ds.sv', 'ex12_tb.sv'])
res = subprocess.run([vsim, '-c', '-do', 'run -all; quit', 'work.tb'], capture_output=True, text=True)
print('\n'.join([line for line in res.stdout.split('\n') if 'RESULT' in line or 'MISMATCH' in line]))
