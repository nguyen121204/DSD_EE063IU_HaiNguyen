`timescale 1ns/1ps
module tb_lab2_ex4;
    reg clk, rst_n, clr, run;
    wire [3:0] m1, m0, s1, s0;
    wire tick;
    integer err;

    stopwatch_core #(.TICK_N(2)) uut (
        .clk(clk), .rst_n(rst_n), .clr(clr), .run(run),
        .m1(m1), .m0(m0), .s1(s1), .s0(s0), .tick(tick)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_lab2_ex4);
        err = 0;
        rst_n = 0; clr = 0; run = 0;
        $display("=== Lab 2 Exp 4: MM:SS Stopwatch Simulation (EEEEIU22093) ===");
        #12; rst_n = 1; run = 1;
        // Wait 62 ticks (125 clocks because tick is registered) -> should reach 01:02
        repeat (125) @(posedge clk);
        #2;
        $display("After 62 ticks: Time = %0d%0d:%0d%0d (expected 01:02)", m1, m0, s1, s0);
        if (m1!==0 || m0!==1 || s1!==0 || s0!==2) err = err + 1;
        // Test pause (run=0)
        run = 0;
        repeat (10) @(posedge clk);
        #2;
        if (m0!==1 || s0!==2) err = err + 1;
        // Test synchronous clear
        clr = 1; @(posedge clk); #2; clr = 0;
        $display("After sync clr: Time = %0d%0d:%0d%0d (expected 00:00)", m1, m0, s1, s0);
        if (m1!==0 || m0!==0 || s1!==0 || s0!==0) err = err + 1;
        #10;
        if (err == 0) $display("ALL TESTS PASSED: ERRORS = 0");
        else          $display("TESTS FAILED: ERRORS = %0d", err);
        $finish;
    end
endmodule
