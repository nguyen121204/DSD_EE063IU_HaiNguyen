`timescale 1ns/1ps
module tb_lab2_ex3;
    reg clk, rst_n, g, d, en;
    reg [7:0] reg_d;
    wire q_lat, q_async, q_sync;
    wire [7:0] reg_q;
    integer err;

    d_latch     u1 (.g(g), .d(d), .q(q_lat));
    dff_async   u2 (.clk(clk), .rst_n(rst_n), .d(d), .q(q_async));
    dff_sync    u3 (.clk(clk), .rst_n(rst_n), .d(d), .q(q_sync));
    reg_en #(8) u4 (.clk(clk), .rst_n(rst_n), .en(en), .d(reg_d), .q(reg_q));

    initial clk = 0;
    always #10 clk = ~clk;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_lab2_ex3);
        err = 0;
        rst_n = 0; g = 1; d = 0; en = 0; reg_d = 8'hA5;
        $display("=== Lab 2 Exp 3: Latch vs DFF vs Reg_En (EEEEIU22093) ===");
        #15; rst_n = 1; // release reset
        #5;  d = 1; g = 1; #5; // latch follows immediately
        if (q_lat !== 1) err = err + 1;
        g = 0; d = 0; #5; // latch holds 1
        if (q_lat !== 1) err = err + 1;
        d = 1; en = 1; reg_d = 8'h93;
        @(posedge clk); #2;
        if (q_async !== 1 || q_sync !== 1 || reg_q !== 8'h93) err = err + 1;
        en = 0; reg_d = 8'hFF;
        @(posedge clk); #2; // reg holds 0x93
        if (reg_q !== 8'h93) err = err + 1;
        // Async vs Sync reset demo between clock edges
        #3; rst_n = 0; #2;
        $display("Mid-cycle rst_n=0: q_async=%b (immediate 0), q_sync=%b (still 1 until clk)", q_async, q_sync);
        if (q_async !== 0 || q_sync !== 1) err = err + 1;
        @(posedge clk); #2;
        $display("After posedge clk: q_async=%b, q_sync=%b (now 0)", q_async, q_sync);
        if (q_sync !== 0) err = err + 1;
        #20;
        if (err == 0) $display("ALL TESTS PASSED: ERRORS = 0");
        else          $display("TESTS FAILED: ERRORS = %0d", err);
        $finish;
    end
endmodule
