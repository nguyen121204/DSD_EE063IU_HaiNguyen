// Testbench for NOT Gate
`timescale 1ns/1ps
module not_gate_tb;
    reg a;
    wire y;

    not_gate uut (.a(a), .y(y));

    initial begin
        $display("===== NOT Gate Simulation =====");
        $display(" a | y");
        $monitor(" %b | %b", a, y);

        a = 0; #10;
        a = 1; #10;

        $display("===== End of Simulation =====");
        $finish;
    end
endmodule
