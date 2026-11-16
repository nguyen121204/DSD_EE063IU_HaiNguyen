import subprocess, os

os.chdir(r'C:\THIS PC\My PC\DSD\HW5_ex05_test')
vlog = r'C:\intelFPGA\20.1\modelsim_ase\win32aloem\vlog.exe'
vsim = r'C:\intelFPGA\20.1\modelsim_ase\win32aloem\vsim.exe'

tb_code = """`timescale 1ns/1ps
module tb;
  reg clk = 0, s = 1;
  wire [3:0] q_gate, q_df, q_bh;
  integer err = 0;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";

  cnt_dn_sset_gate     u_gate (.clk(clk), .s(s), .q(q_gate));
  cnt_dn_sset_dataflow u_df   (.clk(clk), .s(s), .q(q_df));
  cnt_dn_sset_behav    u_bh   (.clk(clk), .s(s), .q(q_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      if (q_gate !== q_bh || q_df !== q_bh) err = err + 1;
      $display("%t | %s s=%b | q_gate=%2d q_df=%2d q_bh=%2d | %s", $time, why, s,
               q_gate, q_df, q_bh, (q_gate === q_bh && q_df === q_bh) ? "OK" : "MISMATCH");
    end
  endtask

  always @(posedge clk) begin #8; check(" clk "); end

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 10 | 4-bit Down Counter with synchronous set");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    $display("  time | event  s | gate / dataflow / behavioral | check");
    @(negedge clk);
    s = 0;
    repeat (18) begin
      @(negedge clk);
    end
    s = 1;
    @(negedge clk);
    s = 0;
    repeat (2) begin
      @(negedge clk);
    end
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 10: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 10: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
"""

with open('ex10_tb_clean.sv', 'w') as f: f.write(tb_code)

subprocess.run([vlog, 'ex10_ds.sv', 'ex10_tb_clean.sv'])
res = subprocess.run([vsim, '-c', '-do', 'run -all; quit', 'work.tb'], capture_output=True, text=True)
print('\n'.join([line for line in res.stdout.split('\n') if 'RESULT' in line or 'MISMATCH' in line]))
