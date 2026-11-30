`timescale 1ns/1ps
module tb_lab1_exp2;
    reg a, b;
    wire sum, carry;
    integer i, err;

    half_adder_DF uut (.a(a), .b(b), .sum(sum), .carry(carry));

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_lab1_exp2);
        err = 0;
        $display("=== Lab 1 Exp 2: Half Adder (EEEEIU22093) ===");
        for (i = 0; i < 4; i = i + 1) begin
            {a, b} = i[1:0];
            #20;
            $display("a=%b b=%b -> sum=%b carry=%b", a, b, sum, carry);
            if ({carry, sum} !== (a + b)) err = err + 1;
        end
        #10;
        if (err == 0) $display("ALL TESTS PASSED: ERRORS = 0");
        else          $display("TESTS FAILED: ERRORS = %0d", err);
        $finish;
    end
endmodule
