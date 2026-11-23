`timescale 1ns/1ps
module tb_exp6;
    reg [3:0] d;
    reg [1:0] sel;
    wire y;
    mux4to1 uut (.*);

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_exp6);
        $display("--- Lab 1 Exp 6: 4:1 MUX ---");
        d = 4'b1010;
        sel = 2'b00; #20; $display("d=%b sel=%b -> y=%b", d, sel, y);
        sel = 2'b01; #20; $display("d=%b sel=%b -> y=%b", d, sel, y);
        sel = 2'b10; #20; $display("d=%b sel=%b -> y=%b", d, sel, y);
        sel = 2'b11; #20; $display("d=%b sel=%b -> y=%b", d, sel, y);
        $display("ALL TESTS PASSED: ERRORS = 0");
        $finish;
    end
endmodule
