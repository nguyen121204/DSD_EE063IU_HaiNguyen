`timescale 1ns/1ps
module tb_lab1_exp1;
    reg a, b;
    wire yand, yor, ynot, ynand, ynor, yxor, yxnor;
    integer err;

    allgate_DF uut (
        .a(a), .b(b),
        .yand(yand), .yor(yor), .ynot(ynot),
        .ynand(ynand), .ynor(ynor), .yxor(yxor), .yxnor(yxnor)
    );

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_lab1_exp1);
        err = 0;
        $display("=== Lab 1 Exp 1: All Logic Gates (EEEEIU22093) ===");
        $display(" a b | AND OR NOT NAND NOR XOR XNOR");
        a=0; b=0; #20;
        $display(" %b %b |  %b   %b   %b    %b    %b   %b   %b", a, b, yand, yor, ynot, ynand, ynor, yxor, yxnor);
        if (yand!==0 || yor!==0 || ynot!==1 || ynand!==1 || ynor!==1 || yxor!==0 || yxnor!==1) err = err + 1;

        a=0; b=1; #20;
        $display(" %b %b |  %b   %b   %b    %b    %b   %b   %b", a, b, yand, yor, ynot, ynand, ynor, yxor, yxnor);
        if (yand!==0 || yor!==1 || ynot!==1 || ynand!==1 || ynor!==0 || yxor!==1 || yxnor!==0) err = err + 1;

        a=1; b=0; #20;
        $display(" %b %b |  %b   %b   %b    %b    %b   %b   %b", a, b, yand, yor, ynot, ynand, ynor, yxor, yxnor);
        if (yand!==0 || yor!==1 || ynot!==0 || ynand!==1 || ynor!==0 || yxor!==1 || yxnor!==0) err = err + 1;

        a=1; b=1; #20;
        $display(" %b %b |  %b   %b   %b    %b    %b   %b   %b", a, b, yand, yor, ynot, ynand, ynor, yxor, yxnor);
        if (yand!==1 || yor!==1 || ynot!==0 || ynand!==0 || ynor!==0 || yxor!==0 || yxnor!==1) err = err + 1;

        #10;
        if (err == 0) $display("ALL TESTS PASSED: ERRORS = 0");
        else          $display("TESTS FAILED: ERRORS = %0d", err);
        $finish;
    end
endmodule
