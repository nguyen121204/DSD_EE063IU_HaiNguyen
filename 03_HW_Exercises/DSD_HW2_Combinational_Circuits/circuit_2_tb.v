// =======================================================
// Testbench for Circuit 2
// =======================================================
`timescale 1ns / 1ps

module circuit_2_tb;
    reg A, B, C;
    wire F;

    circuit_2 uut (
        .A(A),
        .B(B),
        .C(C),
        .F(F)
    );

    initial begin
        $dumpfile("circuit_2_waveform.vcd");
        $dumpvars(0, circuit_2_tb);

        $display("==================================================");
        $display("   DSD HOMEWORK 2 - CIRCUIT 2 SIMULATION");
        $display("==================================================");
        $display(" Time | A B C | F");
        $display("------------------");
        $monitor(" %4t | %b %b %b | %b", $time, A, B, C, F);

        A = 0; B = 0; C = 0; #10;
        A = 0; B = 0; C = 1; #10;
        A = 0; B = 1; C = 0; #10;
        A = 0; B = 1; C = 1; #10;
        A = 1; B = 0; C = 0; #10;
        A = 1; B = 0; C = 1; #10;
        A = 1; B = 1; C = 0; #10;
        A = 1; B = 1; C = 1; #10;

        $display("==================================================");
        $display("   SIMULATION COMPLETED SUCCESSFULLY");
        $display("==================================================");
        $finish;
    end
endmodule
