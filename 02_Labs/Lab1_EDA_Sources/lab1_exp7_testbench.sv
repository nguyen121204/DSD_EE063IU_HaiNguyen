`timescale 1ns/1ps
module tb_lab1_exp7;
    reg [15:0] d;
    reg [3:0]  sel;
    wire y;
    integer i, err;

    mux16to1_STRU uut (.d(d), .sel(sel), .y(y));

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_lab1_exp7);
        err = 0;
        $display("=== Lab 1 Exp 7: 16:1 MUX Structural (EEEEIU22093) ===");
        d = 16'b1010_0101_1100_0011; // 0xA5C3
        for (i = 0; i < 16; i = i + 1) begin
            sel = i[3:0];
            #10;
            $display("d=%h sel=%2d -> y=%b (exp=%b)", d, sel, y, d[sel]);
            if (y !== d[sel]) err = err + 1;
        end
        #10;
        if (err == 0) $display("ALL TESTS PASSED: ERRORS = 0");
        else          $display("TESTS FAILED: ERRORS = %0d", err);
        $finish;
    end
endmodule
