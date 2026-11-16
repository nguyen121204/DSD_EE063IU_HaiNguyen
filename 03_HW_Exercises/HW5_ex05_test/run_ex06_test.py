import subprocess, os

os.chdir(r'C:\THIS PC\My PC\DSD\HW5_ex05_test')

with open(r'C:\THIS PC\My PC\DSD\HW5_ex05_test\sim_ex06_design.sv', 'w') as f:
    import zipfile
    z = zipfile.ZipFile(r'C:\THIS PC\My PC\DSD\HW5_EEEEIU22093_code.zip')
    f.write(z.read('HW5_EEEEIU22093_code/ex06/design.sv').decode('utf-8'))

tb_code = """`timescale 1ns/1ps
module tb;
  reg        g = 1, pre = 0;
  reg  [3:0] d = 4'h0;
  wire [3:0] q_gate, q_df, q_bh;
  integer err = 0;
  integer k, seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";

  latch4_ng_pre_gate     u_gate (.g(g), .d(d), .pre(pre), .q(q_gate));
  latch4_ng_pre_dataflow u_df   (.g(g), .d(d), .pre(pre), .q(q_df));
  latch4_ng_pre_behav    u_bh   (.g(g), .d(d), .pre(pre), .q(q_bh));

  task step(input p, input gv, input [3:0] dv);
    begin
      {pre, g, d} = {p, gv, dv}; #10;
      if (q_gate !== q_bh || q_df !== q_bh) err = err + 1;
      $display("%t | pre=%b g=%b d=%h | q_gate=%h q_df=%h q_bh=%h | %s", $time,
               pre, g, d, q_gate, q_df, q_bh,
               (q_gate === q_bh && q_df === q_bh) ? "OK" : "MISMATCH");
    end
  endtask

  initial begin
    $timeformat(-9, 0, " ns", 6);
    step(0,0,4'h3); step(0,0,4'h6);    // transparent (g = 0)
    step(0,1,4'h9); step(0,1,4'hA);    // hold 6
    step(1,1,4'hA);                    // preset -> F
    step(0,1,4'h2);                    // hold F
    step(0,0,4'h2); step(0,0,4'h8);    // transparent again
    for (k = 0; k < 4 + 93 % 5; k = k + 1)
      step($random(seed) & 1'b1, $random(seed) & 1'b1, $random(seed) & 4'hF);
    step(0, 1, 4'h0);
    $display("RESULT: %0d mismatches -> %s", err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
"""

with open(r'C:\THIS PC\My PC\DSD\HW5_ex05_test\sim_ex06_tb.sv', 'w') as f:
    f.write(tb_code)

vlog = r'C:\intelFPGA\20.1\modelsim_ase\win32aloem\vlog.exe'
vsim = r'C:\intelFPGA\20.1\modelsim_ase\win32aloem\vsim.exe'

subprocess.run([vlog, 'sim_ex06_design.sv', 'sim_ex06_tb.sv'])
res = subprocess.run([vsim, '-c', '-do', 'run -all; quit', 'work.tb'], capture_output=True, text=True)
for line in res.stdout.split('\n'):
    if 'RESULT' in line or 'MISMATCH' in line:
        print(line)
