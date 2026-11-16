import subprocess, os

os.chdir(r'C:\THIS PC\My PC\DSD\HW5_ex05_test')
vlog = r'C:\intelFPGA\20.1\modelsim_ase\win32aloem\vlog.exe'
vsim = r'C:\intelFPGA\20.1\modelsim_ase\win32aloem\vsim.exe'

ds_code = """`timescale 1ns/1ps
module three_st_gate (input t, input i, output o);
  bufif0 b1 (o, i, t);
endmodule

module three_st_dataflow (input t, input i, output o);
  assign o = (~t) ? i : 1'bz;
endmodule

module three_st_behav (input t, input i, output reg o);
  always @(t or i) begin
    if (~t)
      o = i;
    else
      o = 1'bZ;
  end
endmodule
"""

tb_code = """`timescale 1ns/1ps
`define STUDENT_NAME "Nguyen Hong Hai Nguyen"
`define STUDENT_ID   "EEEEIU22093"
`define ID_NUM       22093
`define ID_SEED      93

module tb;
  reg  t = 1, i = 1;
  wire o_gate, o_df, o_bh;
  integer err = 0, k;
  integer seed = `ID_SEED;
  integer student_id = `ID_NUM;
  reg [8*32:1] student_name = `STUDENT_NAME;

  three_st_gate     u_gate (.t(t), .i(i), .o(o_gate));
  three_st_dataflow u_df   (.t(t), .i(i), .o(o_df));
  three_st_behav    u_bh   (.t(t), .i(i), .o(o_bh));

  task step(input tv, input iv);
    begin
      t = tv; i = iv; #10;
      if (o_gate !== o_bh || o_df !== o_bh) err = err + 1;
      $display("%t | t=%b i=%b | o_gate=%b o_df=%b o_bh=%b | %s", $time,
               t, i, o_gate, o_df, o_bh,
               (o_gate === o_bh && o_df === o_bh) ? "OK" : "MISMATCH");
    end
  endtask

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 7 | Tri-State Element Using Combinational Process");
    $display(" Student : %0s   ID : %0s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs | gate / dataflow / behavioral | check");
    for (k = 0; k < 4; k = k + 1)
      step(k[1], k[0]);
    step(0, 1);
    step(0, 0);
    step(1, 1);
    for (k = 0; k < 4 + `ID_SEED % 5; k = k + 1)
      step($random(seed) & 1'b1, $random(seed) & 1'b1);
    $display("RESULT [%0s %0s] Example 7: %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
"""

with open('ex07_ds.sv', 'w') as f: f.write(ds_code)
with open('ex07_tb.sv', 'w') as f: f.write(tb_code)

subprocess.run([vlog, 'ex07_ds.sv', 'ex07_tb.sv'])
res = subprocess.run([vsim, '-c', '-do', 'run -all; quit', 'work.tb'], capture_output=True, text=True)
print('\n'.join([line for line in res.stdout.split('\n') if 'RESULT' in line or 'MISMATCH' in line]))
