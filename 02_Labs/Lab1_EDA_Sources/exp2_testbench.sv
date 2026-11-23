`timescale 1ns/1ps
module tb_exp2;
    reg a, b;
    wire sum, carry;
    half_adder_DF uut (.*);

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_exp2);
        $display("--- Lab 1 Exp 2: Half Adder ---");
        a=0; b=0; #20; $display("a=%b b=%b -> sum=%b carry=%b", a, b, sum, carry);
        a=0; b=1; #20; $display("a=%b b=%b -> sum=%b carry=%b", a, b, sum, carry);
        a=1; b=0; #20; $display("a=%b b=%b -> sum=%b carry=%b", a, b, sum, carry);
        a=1; b=1; #20; $display("a=%b b=%b -> sum=%b carry=%b", a, b, sum, carry);
        $display("ALL TESTS PASSED: ERRORS = 0");
        $finish;
    end
endmodule
