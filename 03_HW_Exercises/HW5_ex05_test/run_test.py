import subprocess, os

os.chdir(r'C:\THIS PC\My PC\DSD\HW5_ex05_test')

code = """`timescale 1ns/1ps
module dlatch_sr_gate (input g, input d, input set, input rst, output q, output qn);
  wire dn, s_n, r_n, pre_n, clr_n;
  not  #1 (dn, d);
  not  #1 (pre_n, set);
  not  #1 (clr_n, rst);
  nand #1 (s_n, d,  g, clr_n);
  nand #1 (r_n, dn, g, pre_n);
  nand #1 (q,  s_n, qn, pre_n);
  nand #1 (qn, r_n, q,  clr_n);
endmodule

module latch_clr_gate (input g, input d, input clr, output q);
  wire qn;
  dlatch_sr_gate u_l (.g(g), .d(d), .set(1'b0), .rst(clr), .q(q), .qn(qn));
endmodule

module latch_clr_dataflow (input g, input d, input clr, output q);
  assign q = clr ? 1'b0 : (g ? d : q);
endmodule

module latch_clr_behav (input g, input d, input clr, output reg q);
  always @(g or d or clr) begin
    if (clr) q <= 1'b0;
    else if (g) q <= d;
  end
endmodule

module tb;
  reg  g = 1, d = 0, clr = 0;
  wire q_gate, q_df, q_bh;
  integer err = 0;
  integer k, seed = 93;

  latch_clr_gate     u_gate (.g(g), .d(d), .clr(clr), .q(q_gate));
  latch_clr_dataflow u_df   (.g(g), .d(d), .clr(clr), .q(q_df));
  latch_clr_behav    u_bh   (.g(g), .d(d), .clr(clr), .q(q_bh));

  task step(input c, input gv, input dv);
    begin
      {clr, g, d} = {c, gv, dv}; #10;
      if (q_gate !== q_bh || q_df !== q_bh) err = err + 1;
      $display("%t | clr=%b g=%b d=%b | q_gate=%b q_df=%b q_bh=%b | %s", $time,
               clr, g, d, q_gate, q_df, q_bh,
               (q_gate === q_bh && q_df === q_bh) ? "OK" : "MISMATCH");
    end
  endtask

  initial begin
    step(0,1,1); step(0,0,0);
    step(1,0,0); step(0,0,1);
    step(0,1,1); step(1,1,1);
    step(0,1,1); step(0,0,0);
    for (k = 0; k < 4 + 93 % 5; k = k + 1)
      step($random(seed), $random(seed), $random(seed));
    step(0, 0, 0);
    $display("RESULT: %0d mismatches -> %s", err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
"""

with open('sim.v', 'w') as f:
    f.write(code)

vlog = r'C:\intelFPGA\20.1\modelsim_ase\win32aloem\vlog.exe'
vsim = r'C:\intelFPGA\20.1\modelsim_ase\win32aloem\vsim.exe'

subprocess.run([vlog, 'sim.v'])
res = subprocess.run([vsim, '-c', '-do', 'run -all; quit', 'work.tb'], capture_output=True, text=True)
for line in res.stdout.split('\n'):
    if 'RESULT' in line or 'MISMATCH' in line or '110' in line:
        print(line)
