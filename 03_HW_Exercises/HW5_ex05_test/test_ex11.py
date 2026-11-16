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

// ---------------- (1) Gate-level / structural model ----------------
module cnt_aload_gate (input clk, input load, input [3:0] d, output [3:0] q);
  wire [3:0] inc, set, rst, dn, qn;
  wire t2, t3;
  not g0 (inc[0], q[0]);
  xor g1 (inc[1], q[1], q[0]);
  and a2 (t2, q[1], q[0]);
  xor g2 (inc[2], q[2], t2);
  and a3 (t3, t2, q[2]);
  xor g3 (inc[3], q[3], t3);
  genvar i;
  generate for (i = 0; i < 4; i = i + 1) begin : slice
    not n  (dn[i], d[i]);
    and as (set[i], load, d[i]);
    and ar (rst[i], load, dn[i]);
    dff_sr_gate ff (.clk(clk), .d(inc[i]), .set(set[i]), .rst(rst[i]),
                    .q(q[i]), .qn(qn[i]));
  end endgenerate
endmodule

// ---------------- (2) Data-flow model ----------------
module cnt_aload_dataflow (input clk, input load, input [3:0] d, output [3:0] q);
  wire [3:0] inc, m;
  assign inc = q + 4'd1;
  assign m = load ? d : (~clk ? inc : m);
  assign q = load ? d : ( clk ? m   : q);
endmodule

// ---------------- (3) Behavioral model ----------------
module cnt_aload_behav (input clk, input load, input [3:0] d, output [3:0] q);
  reg [3:0] tmp;
  always @(posedge clk or posedge load)
  begin
    if (load)
      tmp <= d;
    else
      tmp <= tmp + 1'b1;
  end
  assign q = tmp;
endmodule
"""

tb_code = """`timescale 1ns/1ps
module tb;
  reg clk = 0, load = 0;
  reg [3:0] d = 4'd0;
  wire [3:0] q_gate, q_df, q_bh;
  integer err = 0;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";

  cnt_aload_gate     u_gate (.clk(clk), .load(load), .d(d), .q(q_gate));
  cnt_aload_dataflow u_df   (.clk(clk), .load(load), .d(d), .q(q_df));
  cnt_aload_behav    u_bh   (.clk(clk), .load(load), .d(d), .q(q_bh));

  always #10 clk = ~clk;

  task check(input [8*5:1] why);
    begin
      if (q_gate !== q_bh || q_df !== q_bh) err = err + 1;
      $display("%t | %s load=%b d=%2d | q_gate=%2d q_df=%2d q_bh=%2d | %s", $time, why, load, d,
               q_gate, q_df, q_bh, (q_gate === q_bh && q_df === q_bh) ? "OK" : "MISMATCH");
    end
  endtask

  always @(posedge clk) begin #8; check(" clk "); end

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd");
    $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 11 | 4-bit Up Counter with async load");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    $display("  time | event load   d | gate / dataflow / behavioral | check");
    #2 d = 4'd3; load = 1; #4 check("load ");   // load 3 before any clock edge
    #1 load = 0;                                // release 3 ns before the edge
    repeat (4) begin
      @(negedge clk);
    end
    #3 d = 4'd13; load = 1; #4 check("load "); // async load mid-cycle
    #1 load = 0;                                // released well before the edge
    repeat (5) begin
      @(negedge clk);
    end
    if (err == 0)
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 11: 0 mismatches -> PASS");
    else
      $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 11: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
"""

with open('ex11_ds.sv', 'w') as f: f.write(ds_code)
with open('ex11_tb.sv', 'w') as f: f.write(tb_code)

subprocess.run([vlog, 'ex11_ds.sv', 'ex11_tb.sv'])
res = subprocess.run([vsim, '-c', '-do', 'run -all; quit', 'work.tb'], capture_output=True, text=True)
print('\n'.join([line for line in res.stdout.split('\n') if 'RESULT' in line or 'MISMATCH' in line]))
