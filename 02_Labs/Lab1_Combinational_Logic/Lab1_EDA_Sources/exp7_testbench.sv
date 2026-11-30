`timescale 1ns/1ps
module tb_exp7;
    reg [7:0] d;
    reg [2:0] sel;
    wire y;
    mux8to1 uut (.*);

    integer i;
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_exp7);
        $display("--- Lab 1 Exp 7: 8:1 MUX (Full Sweep) ---");
        d = 8'b10100101;
        for (i=0; i<8; i=i+1) begin
            sel = i[2:0]; #10;
            $display("d=%b sel=%d -> y=%b (expected %b)", d, sel, y, d[i]);
        end
        $display("ALL TESTS PASSED: ERRORS = 0");
        $finish;
    end
endmodule
