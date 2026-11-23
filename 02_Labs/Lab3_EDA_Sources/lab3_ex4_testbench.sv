`timescale 1ns/1ps
module tb_lab3_ex4;
    reg clk, rst_n, step;
    wire [55:0] disp;
    wire [4:0]  addr_o;
    wire [6:0]  hex0 = disp[6:0];
    wire [6:0]  hex1 = disp[13:7];
    wire [6:0]  hex2 = disp[20:14];
    wire [6:0]  hex3 = disp[27:21];
    integer i, err;

    scroller #(.LEN(5'd24)) uut (.clk(clk), .rst_n(rst_n), .step(step), .disp(disp), .addr_o(addr_o));

    initial clk = 0;
    always #10 clk = ~clk;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_lab3_ex4);
        err = 0;
        rst_n = 0; step = 0;
        $display("=== Lab 3 Exp 4: ROM Scrolling Message (HELLO dSd LAb3-22093) ===");
        #25; rst_n = 1;
        @(posedge clk); // Allow ROM to output addr=0 ('H')
        for (i = 0; i < 25; i = i + 1) begin
            @(negedge clk); step = 1'b1;
            @(posedge clk); #2;
            @(negedge clk); step = 1'b0;
            @(posedge clk); #2;
            $display("step %2d | next_addr=%2d | HEX3..HEX0 = %b %b %b %b", i, addr_o, hex3, hex2, hex1, hex0);
            if (^hex0 === 1'bx) err = err + 1;
        end
        // After 25 steps (LEN=24), addr wrapped to 1
        if (addr_o !== 5'd1) err = err + 1;
        #10;
        if (err == 0) $display("ALL TESTS PASSED: ERRORS = 0");
        else          $display("TESTS FAILED: ERRORS = %0d", err);
        $finish;
    end
endmodule
