import subprocess, os

os.chdir(r'C:\THIS PC\My PC\DSD\HW5_ex05_test')
vlog = r'C:\intelFPGA\20.1\modelsim_ase\win32aloem\vlog.exe'
vsim = r'C:\intelFPGA\20.1\modelsim_ase\win32aloem\vsim.exe'

ds_code = """`timescale 1ns/1ps
module three_st2_gate     (input t, input i, output o);
  bufif0 b1 (o, i, t);
endmodule

module three_st2_dataflow (input t, input i, output o);
  assign o = (~t) ? i : 1'bZ;
endmodule

module three_st2_behav    (input t, input i, output reg o);
  always @*
    if (~t) o = i;
    else    o = 1'bz;
endmodule
"""

tb_code = """`timescale 1ns/1ps
`define STUDENT_NAME "Nguyen Hong Hai Nguyen"
`define STUDENT_ID   "EEEEIU22093"
`define ID_NUM       22093
`define ID_SEED      93

module tb;
  reg  ta = 0, tb_ = 0, ia = 1, ib = 1;
  wire bus_gate, bus_df, bus_bh;
  integer err = 0;
  integer seed = `ID_SEED;
  integer student_id = `ID_NUM;
  reg [8*32:1] student_name = `STUDENT_NAME;

  three_st2_gate     ga (.t(ta),  .i(ia), .o(bus_gate));
  three_st2_gate     gb (.t(tb_), .i(ib), .o(bus_gate));
  three_st2_dataflow da (.t(ta),  .i(ia), .o(bus_df));
  three_st2_dataflow db (.t(tb_), .i(ib), .o(bus_df));
  three_st2_behav    ba (.t(ta),  .i(ia), .o(bus_bh));
  three_st2_behav    bb (.t(tb_), .i(ib), .o(bus_bh));

  task step(input a_t, input a_i, input b_t, input b_i, input [8*11:1] what);
    begin
      ta = a_t; ia = a_i; tb_ = b_t; ib = b_i; #10;
      if (bus_gate !== bus_bh || bus_df !== bus_bh) err = err + 1;
      $display("%t | ta=%b ia=%b tb=%b ib=%b | bus: gate=%b df=%b bh=%b | %s | %s",
               $time, ta, ia, tb_, ib, bus_gate, bus_df, bus_bh, what,
               (bus_gate === bus_bh && bus_df === bus_bh) ? "OK" : "MISMATCH");
    end
  endtask

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 8 | Shared Bus with Two Tri-State Drivers");
    $display(" Student : %0s   ID : %0s", `STUDENT_NAME, `STUDENT_ID);
    $display("==============================================================");
    $display("  time | inputs            | bus: gate / df / bh | test case   | check");
    step(1,0, 1,0, "floating   ");
    step(0,1, 1,0, "A drives 1 ");
    step(0,0, 1,1, "A drives 0 ");
    step(1,0, 0,1, "B drives 1 ");
    step(1,1, 0,0, "B drives 0 ");
    step(0,1, 0,0, "CONTENTION ");
    step(0,1, 0,1, "both same  ");
    step(1,1, 1,1, "floating   ");
    $display("RESULT [%0s %0s] Example 8: %0d mismatches -> %s",
             `STUDENT_NAME, `STUDENT_ID, err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
"""

with open('ex08_ds.sv', 'w') as f: f.write(ds_code)
with open('ex08_tb.sv', 'w') as f: f.write(tb_code)

subprocess.run([vlog, 'ex08_ds.sv', 'ex08_tb.sv'])
res = subprocess.run([vsim, '-c', '-do', 'run -all; quit', 'work.tb'], capture_output=True, text=True)
print('\n'.join([line for line in res.stdout.split('\n') if 'RESULT' in line or 'MISMATCH' in line or 'CONTENTION' in line]))
