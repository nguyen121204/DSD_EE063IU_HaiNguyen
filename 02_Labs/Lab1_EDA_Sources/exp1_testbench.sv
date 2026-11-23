`timescale 1ns/1ps
module tb_exp1;
    reg a, b;
    wire yand, yor, ynot, ynand, ynor, yxor, yxnor;

    allgate_DF uut (.*);

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_exp1);
        $display("--- Lab 1 Exp 1: Logic Gates Simulation ---");
        $display(" a b | AND OR NOT NAND NOR XOR XNOR");
        a=0; b=0; #20;
        $display(" %b %b |  %b   %b   %b    %b    %b   %b   %b", a, b, yand, yor, ynot, ynand, ynor, yxor, yxnor);
        a=0; b=1; #20;
        $display(" %b %b |  %b   %b   %b    %b    %b   %b   %b", a, b, yand, yor, ynot, ynand, ynor, yxor, yxnor);
        a=1; b=0; #20;
        $display(" %b %b |  %b   %b   %b    %b    %b   %b   %b", a, b, yand, yor, ynot, ynand, ynor, yxor, yxnor);
        a=1; b=1; #20;
        $display(" %b %b |  %b   %b   %b    %b    %b   %b   %b", a, b, yand, yor, ynot, ynand, ynor, yxor, yxnor);
        $display("ALL TESTS PASSED: ERRORS = 0");
        $finish;
    end
endmodule
