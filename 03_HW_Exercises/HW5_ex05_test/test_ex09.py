import subprocess, os

os.chdir(r'C:\THIS PC\My PC\DSD\HW5_ex05_test')
vlog = r'C:\intelFPGA\20.1\modelsim_ase\win32aloem\vlog.exe'
vsim = r'C:\intelFPGA\20.1\modelsim_ase\win32aloem\vsim.exe'

ds_code = """`timescale 1ns/1ps

// D flip-flop, positive edge, active-HIGH asynchronous set / reset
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

module dff_r_gate (input clk, input d, input rst, output q);
  wire qn;
  dff_sr_gate u (.clk(clk), .d(d), .set(1'b0), .rst(rst), .q(q), .qn(qn));
endmodule

// ---------------- (1) Gate-level / structural model ----------------
module cnt_up_aclr_gate (input clk, input clr, output [3:0] q);
  wire [3:0] d;
  wire t2, t3;
  not g0 (d[0], q[0]);                 // D0 = Q0'
  xor g1 (d[1], q[1], q[0]);           // D1 = Q1 ^ Q0
  and a2 (t2,   q[1], q[0]);
  xor g2 (d[2], q[2], t2);             // D2 = Q2 ^ Q1Q0
  and a3 (t3,   t2,   q[2]);
  xor g3 (d[3], q[3], t3);             // D3 = Q3 ^ Q2Q1Q0
  dff_r_gate ff0 (.clk(clk), .d(d[0]), .rst(clr), .q(q[0]));
  dff_r_gate ff1 (.clk(clk), .d(d[1]), .rst(clr), .q(q[1]));
  dff_r_gate ff2 (.clk(clk), .d(d[2]), .rst(clr), .q(q[2]));
  dff_r_gate ff3 (.clk(clk), .d(d[3]), .rst(clr), .q(q[3]));
endmodule

// ---------------- (2) Data-flow model ----------------
module cnt_up_aclr_dataflow (input clk, input clr, output [3:0] q);
  wire [3:0] d, m;
  assign d[0] = ~q[0];
  assign d[1] = q[1] ^ q[0];
  assign d[2] = q[2] ^ (q[1] & q[0]);
  assign d[3] = q[3] ^ (q[2] & q[1] & q[0]);
  assign m = clr ? 4'b0000 : (~clk ? d : m);   // master latch + async clear
  assign q = clr ? 4'b0000 : ( clk ? m : q);   // slave  latch + async clear
endmodule

// ---------------- (3) Behavioral model ----------------
module cnt_up_aclr_behav (input clk, input clr, output [3:0] q);
  reg [3:0] tmp;
  always @(posedge clk or posedge clr)
  begin
    if (clr)
      tmp <= 4'b0000;
    else
      tmp <= tmp + 1'b1;
  end
  assign q = tmp;
endmodule
"""

tb_code = """`timescale 1ns/1ps
`define STUDENT_NAME "Nguyen Hong Hai Nguyen"
`define STUDENT_ID   "EEEEIU22093"
`define ID_NUM       22093
`define ID_SEED      93

module tb;
  reg clk = 0, clr = 1;
  wire [3:0] q_gate, q_df, q_bh;
  integer err = 0;
  integer seed = `ID_SEED;
  integer student_id = `ID_NUM;
  reg [8*32:1] student_name = `STUDENT_NAME;

  cnt_up_aclr_gate     u_gate (.clk(clk), .clr(clr), .q(q_gate));
  cnt_up_aclr_dataflow u_df   (.clk(clk), .clr(clr), .q(q_df));
  cnt_up_aclr_behav    u_bh   (.clk(clk), .clr(clr), .q(q_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      if (q_gate !== q_bh || q_df !== q_bh) err = err + 1;
      $display("%t | %s clr=%b | q_gate=%2d q_df=%2d q_bh=%2d | %s", $time, why, clr,
               q_gate, q_df, q_bh, (q_gate === q_bh && q_df === q_bh) ? "OK" : "MISMATCH");
    end
  endtask

  always @(posedge clk) begin #8; check(" clk "); end

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 9 | 4-bit Up Counter with async clear");
    $display(" Student : %0s   ID : %0s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | event clr | gate / dataflow / behavioral | check");
    #15 clr = 0;                          // release clear
    repeat (17) @(negedge clk);           // count 0..15 and wrap
    #4 clr = 1; #5 check("async");        // asynchronous clear mid-cycle
    #4 clr = 0;
    repeat (3) @(negedge clk);
    $display("RESULT [%0s %0s] Example 9: %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
"""

with open('ex09_ds.sv', 'w') as f: f.write(ds_code)
with open('ex09_tb.sv', 'w') as f: f.write(tb_code)

subprocess.run([vlog, 'ex09_ds.sv', 'ex09_tb.sv'])
res = subprocess.run([vsim, '-c', '-do', 'run -all; quit', 'work.tb'], capture_output=True, text=True)
print('\n'.join([line for line in res.stdout.split('\n') if 'RESULT' in line or 'MISMATCH' in line or 'async' in line]))
