`timescale 1ns/1ps
module tb_lab3_ex1;
    reg clk, rst_n, key_n;
    wire pulse, pressed;
    integer pulse_cnt, err;

    key_pulse uut (.clk(clk), .rst_n(rst_n), .key_n(key_n), .pulse(pulse), .pressed(pressed));

    initial clk = 0;
    always #10 clk = ~clk;

    always @(posedge clk) begin
        if (rst_n && pulse) pulse_cnt = pulse_cnt + 1;
    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_lab3_ex1);
        err = 0; pulse_cnt = 0;
        rst_n = 0; key_n = 1;
        $display("=== Lab 3 Exp 1: Synchronizer & Edge Detector (EEEEIU22093) ===");
        #25; rst_n = 1;
        // Press 1 (held for 5 clock cycles -> must generate exactly 1 pulse)
        #13; key_n = 0;
        repeat (5) @(posedge clk);
        key_n = 1;
        repeat (4) @(posedge clk);
        $display("After Press 1 (held 5 cycles): pulse_cnt=%0d (exp 1)", pulse_cnt);
        if (pulse_cnt !== 1) err = err + 1;

        // Press 2 (held for 4 clock cycles -> must increment to 2)
        #7; key_n = 0;
        repeat (4) @(posedge clk);
        key_n = 1;
        repeat (4) @(posedge clk);
        $display("After Press 2 (held 4 cycles): pulse_cnt=%0d (exp 2)", pulse_cnt);
        if (pulse_cnt !== 2) err = err + 1;

        #10;
        if (err == 0) $display("ALL TESTS PASSED: ERRORS = 0");
        else          $display("TESTS FAILED: ERRORS = %0d", err);
        $finish;
    end
endmodule
