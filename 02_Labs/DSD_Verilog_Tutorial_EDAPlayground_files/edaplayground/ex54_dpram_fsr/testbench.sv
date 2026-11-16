`timescale 1ns/1ps
module tb;
  reg        clk = 0, we = 0;
  reg  [4:0] a = 0, dpra = 0;
  reg  [3:0] di = 0;
  wire [3:0] spo_gate, spo_df, spo_bh, dpo_gate, dpo_df, dpo_bh;
  integer    err = 0;
  reg  [8*16:1] what;

  dpram_fsr_gate     u_gate (.clk(clk), .we(we), .a(a), .dpra(dpra), .di(di),
                         .spo(spo_gate), .dpo(dpo_gate));
  dpram_fsr_dataflow u_df   (.clk(clk), .we(we), .a(a), .dpra(dpra), .di(di),
                         .spo(spo_df),   .dpo(dpo_df));
  dpram_fsr_behav    u_bh   (.clk(clk), .we(we), .a(a), .dpra(dpra), .di(di),
                         .spo(spo_bh),   .dpo(dpo_bh));

  always #10 clk = ~clk;

  task op(input w, input [4:0] pa, input [4:0] pb, input [3:0] d, input [8*16:1] txt);
    begin
      @(negedge clk) begin we = w; a = pa; dpra = pb; di = d; what = txt; end
      @(posedge clk) #8;
      if ((spo_gate ^ 0) !== (spo_bh ^ 0) || (spo_df ^ 0) !== (spo_bh ^ 0) ||
          (dpo_gate ^ 0) !== (dpo_bh ^ 0) || (dpo_df ^ 0) !== (dpo_bh ^ 0))
        err = err + 1;
      $display("%t | %s | we=%b a=%2d dpra=%2d di=%h | spo: %h %h %h | dpo: %h %h %h",
               $time, what, we, a, dpra, di,
               spo_gate, spo_df, spo_bh, dpo_gate, dpo_df, dpo_bh);
    end
  endtask

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    op(1, 1, 1, 4'hA, "wr A[1]=A     ");
    op(1, 2, 1, 4'h5, "wr A[2]=5     ");
    op(1, 3, 2, 4'hC, "wr A[3]=C     ");
    op(0, 3, 1, 4'h0, "rd A[3] B[1]  ");
    op(0, 2, 3, 4'h0, "rd A[2] B[3]  ");
    op(1, 1, 1, 4'h7, "wr A[1]=7,rdB1");
    op(0, 2, 1, 4'h0, "rd A[2] B[1]  ");
    $display("RESULT: %0d mismatches -> %s", err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
