// Testbench for XOR Gate
`timescale 1ns/1ps
module xor_gate_tb;
    reg a, b;
    wire y;

    xor_gate uut (.a(a), .b(b), .y(y));

    initial begin
        $display("===== XOR Gate Simulation =====");
        $display(" a b | y");
        $monitor(" %b %b | %b", a, b, y);

        a = 0; b = 0; #10;
        a = 0; b = 1; #10;
        a = 1; b = 0; #10;
        a = 1; b = 1; #10;

        $display("===== End of Simulation =====");
        $finish;
    end
endmodule
