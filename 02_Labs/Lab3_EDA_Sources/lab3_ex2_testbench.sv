`timescale 1ns/1ps
module tb_lab3_ex2;
    reg clk, rst_n, en, din;
    wire match_moore, match_mealy;
    wire [2:0] st_moore;
    wire [1:0] st_mealy;
    reg [0:9] seq;
    integer i, moore_hits, mealy_hits, err;

    det1011_moore u_moore (.clk(clk), .rst_n(rst_n), .en(en), .din(din), .match(match_moore), .state(st_moore));
    det1011_mealy u_mealy (.clk(clk), .rst_n(rst_n), .en(en), .din(din), .match(match_mealy), .state(st_mealy));

    initial clk = 0;
    always #10 clk = ~clk;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_lab3_ex2);
        err = 0; moore_hits = 0; mealy_hits = 0;
        rst_n = 0; en = 0; din = 0;
        seq = 10'b1011011001; // Two overlapping "1011": bits 0..3 and bits 3..6
        $display("=== Lab 3 Exp 2: Overlapping 1011 Moore & Mealy FSM (EEEEIU22093) ===");
        #25; rst_n = 1; en = 1;
        for (i = 0; i < 10; i = i + 1) begin
            @(negedge clk);
            din = seq[i];
            #2;
            if (match_mealy) mealy_hits = mealy_hits + 1;
            @(posedge clk);
            #2;
            if (match_moore) moore_hits = moore_hits + 1;
            $display("bit[%0d]=%b | Moore(st=%0d, match=%b) | Mealy(st=%0d, match=%b)",
                     i, din, st_moore, match_moore, st_mealy, match_mealy);
        end
        $display("Total overlapping hits -> Moore=%0d (exp 2), Mealy=%0d (exp 2)", moore_hits, mealy_hits);
        if (moore_hits !== 2 || mealy_hits !== 2) err = err + 1;
        #20;
        if (err == 0) $display("ALL TESTS PASSED: ERRORS = 0");
        else          $display("TESTS FAILED: ERRORS = %0d", err);
        $finish;
    end
endmodule
