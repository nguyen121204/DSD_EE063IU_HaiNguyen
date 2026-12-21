`timescale 1ns/1ps
module tb_lab1_exp3;
    reg a, b, cin;
    wire sum, cout;
    integer i, err;

    full_adder_DF uut (.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_lab1_exp3);
        err = 0;
        $display("=== Lab 1 Exp 3: Full Adder (EEEEIU22093) ===");
        for (i = 0; i < 8; i = i + 1) begin
            {a, b, cin} = i[2:0];
            #20;
            $display("a=%b b=%b cin=%b -> sum=%b cout=%b", a, b, cin, sum, cout);
            if ({cout, sum} !== (a + b + cin)) err = err + 1;
        end
        #10;
        if (err == 0) $display("ALL TESTS PASSED: ERRORS = 0");
        else          $display("TESTS FAILED: ERRORS = %0d", err);
        $finish;
    end
endmodule
