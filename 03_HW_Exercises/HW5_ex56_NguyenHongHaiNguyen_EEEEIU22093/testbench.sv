`timescale 1ns/1ps
module tb;
  integer seed = 93;
  integer student_id = 22093;
  reg [8*32:1] student_name = "Nguyen Hong Hai Nguyen";
  reg        clk = 0, wea = 0;
  reg        ena = 0, enb = 0;
  reg  [4:0] addra = 0, addrb = 0;
  reg  [3:0] dia = 0;
  wire [3:0] doa_gate, doa_df, doa_bh, dob_gate, dob_df, dob_bh;
  integer    err = 0;
  reg  [8*16:1] what;

  dpram_en_gate     u_gate (.clk(clk), .ena(ena), .enb(enb), .wea(wea),
                         .addra(addra), .addrb(addrb), .dia(dia),
                         .doa(doa_gate), .dob(dob_gate));
  dpram_en_dataflow u_df   (.clk(clk), .ena(ena), .enb(enb), .wea(wea),
                         .addra(addra), .addrb(addrb), .dia(dia),
                         .doa(doa_df),   .dob(dob_df));
  dpram_en_behav    u_bh   (.clk(clk), .ena(ena), .enb(enb), .wea(wea),
                         .addra(addra), .addrb(addrb), .dia(dia),
                         .doa(doa_bh),   .dob(dob_bh));

  always #10 clk = ~clk;

  task op(input ea, input eb, input w, input [4:0] pa, input [4:0] pb, input [3:0] d, input [8*16:1] txt);
    begin
      @(negedge clk) begin ena = ea; enb = eb; wea = w; addra = pa; addrb = pb; dia = d; what = txt; end
      @(posedge clk) #8;
      if ((doa_gate ^ 0) !== (doa_bh ^ 0) || (doa_df ^ 0) !== (doa_bh ^ 0) ||
          (dob_gate ^ 0) !== (dob_bh ^ 0) || (dob_df ^ 0) !== (dob_bh ^ 0))
        err = err + 1;
      $display("%t | %s | ena=%b enb=%b wea=%b addra=%2d addrb=%2d dia=%h | doa: %h %h %h | dob: %h %h %h",
               $time, what, ena, enb, wea, addra, addrb, dia,
               doa_gate, doa_df, doa_bh, dob_gate, dob_df, dob_bh);
    end
  endtask

  initial begin
    $timeformat(-9, 0, " ns", 6);
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("==============================================================");
    $display(" DSD HW5 | Example 56 | Dual-Port RAM with Clock Enable");
    $display(" Student : Nguyen Hong Hai Nguyen   ID : EEEEIU22093");
    $display("==============================================================");
    op(1,1, 1, 1, 1, 4'hA, "wr A[1]=A     ");
    op(1,1, 1, 2, 1, 4'h5, "wr A[2]=5     ");
    op(1,1, 1, 3, 2, 4'hC, "wr A[3]=C     ");
    op(1,1, 0, 3, 1, 4'h0, "rd A[3] B[1]  ");
    op(1,0, 0, 2, 3, 4'h0, "enb=0: B holds");
    op(0,1, 1, 1, 3, 4'h7, "ena=0: no wr  ");
    op(1,1, 1, 1, 3, 4'h7, "wr A[1]=7     ");
    op(1,1, 0, 2, 1, 4'h0, "rd A[2] B[1]  ");
    if (err == 0) $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 56: 0 mismatches -> PASS"); else $display("RESULT [Nguyen Hong Hai Nguyen EEEEIU22093] Example 56: %0d mismatches -> FAIL", err);
    $finish;
  end
endmodule
