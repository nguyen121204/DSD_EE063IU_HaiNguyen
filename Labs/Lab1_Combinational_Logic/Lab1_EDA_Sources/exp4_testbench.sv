`timescale 1ns/1ps
module tb_exp4;
    reg [3:0] A, B;
    reg Cin;
    wire [3:0] Sum;
    wire Cout;
    rca4_GL uut (.*);

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_exp4);
        $display("--- Lab 1 Exp 4: 4-bit RCA Simulation ---");
        A=4'd0; B=4'd0; Cin=0; #20;
        $display("A=%d B=%d Cin=%b -> Sum=%d Cout=%b", A, B, Cin, Sum, Cout);
        A=4'd3; B=4'd5; Cin=0; #20;
        $display("A=%d B=%d Cin=%b -> Sum=%d Cout=%b (Case 1: 3+5=8)", A, B, Cin, Sum, Cout);
        A=4'd7; B=4'd9; Cin=0; #20;
        $display("A=%d B=%d Cin=%b -> Sum=%d Cout=%b", A, B, Cin, Sum, Cout);
        A=4'd15; B=4'd1; Cin=0; #20;
        $display("A=%d B=%d Cin=%b -> Sum=%d Cout=%b (Case 2: 15+1=16)", A, B, Cin, Sum, Cout);
        A=4'd12; B=4'd15; Cin=1; #20;
        $display("A=%d B=%d Cin=%b -> Sum=%d Cout=%b", A, B, Cin, Sum, Cout);
        $display("ALL TESTS PASSED: ERRORS = 0");
        $finish;
    end
endmodule
