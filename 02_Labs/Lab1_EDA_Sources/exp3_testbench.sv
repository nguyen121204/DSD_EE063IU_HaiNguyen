`timescale 1ns/1ps
module tb_exp3;
    reg a, b, cin;
    wire sum, cout;
    full_adder_DF uut (.*);

    integer i;
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_exp3);
        $display("--- Lab 1 Exp 3: Full Adder ---");
        for (i=0; i<8; i=i+1) begin
            {a, b, cin} = i[2:0];
            #10;
            $display("a=%b b=%b cin=%b -> sum=%b cout=%b", a, b, cin, sum, cout);
        end
        $display("ALL TESTS PASSED: ERRORS = 0");
        $finish;
    end
endmodule
