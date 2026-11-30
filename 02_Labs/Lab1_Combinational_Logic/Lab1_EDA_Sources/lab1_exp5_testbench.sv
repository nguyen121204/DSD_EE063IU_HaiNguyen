`timescale 1ns/1ps
module tb_lab1_exp5;
    reg d0, d1, sel;
    wire y;
    integer i, err;

    mux2to1 uut (.d0(d0), .d1(d1), .sel(sel), .y(y));

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_lab1_exp5);
        err = 0;
        $display("=== Lab 1 Exp 5: 2:1 Multiplexer (EEEEIU22093) ===");
        for (i = 0; i < 8; i = i + 1) begin
            {sel, d1, d0} = i[2:0];
            #20;
            $display("sel=%b d1=%b d0=%b -> y=%b", sel, d1, d0, y);
            if (y !== (sel ? d1 : d0)) err = err + 1;
        end
        #10;
        if (err == 0) $display("ALL TESTS PASSED: ERRORS = 0");
        else          $display("TESTS FAILED: ERRORS = %0d", err);
        $finish;
    end
endmodule
