`timescale 1ns/1ps
module tb_lab1_exp6;
    reg [3:0] d;
    reg [1:0] sel;
    wire y;
    integer i, err;

    mux4to1 uut (.d(d), .sel(sel), .y(y));

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_lab1_exp6);
        err = 0;
        $display("=== Lab 1 Exp 6: 4:1 Multiplexer (EEEEIU22093) ===");
        d = 4'b1010;
        for (i = 0; i < 4; i = i + 1) begin
            sel = i[1:0];
            #20;
            $display("d=%b sel=%b -> y=%b (exp=%b)", d, sel, y, d[sel]);
            if (y !== d[sel]) err = err + 1;
        end
        d = 4'b0101;
        for (i = 0; i < 4; i = i + 1) begin
            sel = i[1:0];
            #20;
            $display("d=%b sel=%b -> y=%b (exp=%b)", d, sel, y, d[sel]);
            if (y !== d[sel]) err = err + 1;
        end
        #10;
        if (err == 0) $display("ALL TESTS PASSED: ERRORS = 0");
        else          $display("TESTS FAILED: ERRORS = %0d", err);
        $finish;
    end
endmodule
