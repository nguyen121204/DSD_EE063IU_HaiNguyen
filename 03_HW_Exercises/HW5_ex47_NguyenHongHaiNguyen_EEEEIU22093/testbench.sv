`timescale 1ns/1ps
module tb;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";
  reg        clk = 0, we = 0, en = 0;
  reg  [4:0] addr = 0;
  reg  [3:0] di = 0;
  wire [3:0] d_gate, d_df, d_bh;
  integer    err = 0;
  reg  [8*16:1] what;

  ram_wf_gate     u_gate (.clk(clk), .we(we), .en(en), .addr(addr), .di(di), .dout(d_gate));
  ram_wf_dataflow u_df   (.clk(clk), .we(we), .en(en), .addr(addr), .di(di), .dout(d_df));
  ram_wf_behav    u_bh   (.clk(clk), .we(we), .en(en), .addr(addr), .di(di), .dout(d_bh));

  always #10 clk = ~clk;

  // apply one operation in the clock-low phase, check 8 ns after the edge
  task op(input e, input w, input [4:0] ad, input [3:0] d, input [8*16:1] txt);
    begin
      @(negedge clk) begin en = e; we = w; addr = ad; di = d; what = txt; end
      @(posedge clk) #8;
      if ((d_gate ^ 0) !== (d_bh ^ 0) || (d_df ^ 0) !== (d_bh ^ 0)) err = err + 1;
      $display("%t | %s | en=%b we=%b addr=%2d di=%h | dout gate=%h df=%h bh=%h | %s", $time,
               what, en, we, addr, di, d_gate, d_df, d_bh,
               ((d_gate ^ 0) === (d_bh ^ 0) && (d_df ^ 0) === (d_bh ^ 0)) ? "OK" : "MISMATCH");
    end
  endtask

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 47 | 32x4 Synchronous RAM (Write-First)");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    op(1,1, 1,4'hA, "write [1]=A   ");
    op(1,1, 2,4'h5, "write [2]=5   ");
    op(1,1, 3,4'hC, "write [3]=C   ");
    op(1,0, 1,4'h0, "read  [1]     ");
    op(1,0, 2,4'h0, "read  [2]     ");
    op(1,0, 3,4'h0, "read  [3]     ");
    op(1,1, 2,4'h9, "wr [2]=9 (R+W)");
    op(1,0, 2,4'h0, "read  [2]     ");
    op(0,0, 1,4'h0, "en=0: disabled");
    op(0,1, 1,4'hF, "en=0: wr ignored");
    op(1,0, 1,4'h0, "read  [1]     ");
    if (err == 0) $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 47: 0 mismatches -> PASS"); else $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 47: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
