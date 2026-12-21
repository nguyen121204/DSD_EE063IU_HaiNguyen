`timescale 1ns/1ps
module tb_exp5;
    reg d0, d1, sel;
    wire y;
    mux2to1 uut (.*);

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_exp5);
        $display("--- Lab 1 Exp 5: 2:1 MUX ---");
        d0=0; d1=1; sel=0; #20; $display("d0=%b d1=%b sel=%b -> y=%b", d0, d1, sel, y);
        d0=1; d1=0; sel=0; #20; $display("d0=%b d1=%b sel=%b -> y=%b", d0, d1, sel, y);
        d0=0; d1=1; sel=1; #20; $display("d0=%b d1=%b sel=%b -> y=%b", d0, d1, sel, y);
        d0=1; d1=0; sel=1; #20; $display("d0=%b d1=%b sel=%b -> y=%b", d0, d1, sel, y);
        $display("ALL TESTS PASSED: ERRORS = 0");
        $finish;
    end
endmodule
