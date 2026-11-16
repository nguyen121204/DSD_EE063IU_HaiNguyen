// =======================================================
// Testbench for Circuit 1
// =======================================================
`timescale 1ns / 1ps

module circuit_1_tb;
    reg A, B, C;
    wire F;

    // Instantiate Design Under Test (DUT)
    circuit_1 uut (
        .A(A),
        .B(B),
        .C(C),
        .F(F)
    );

    initial begin
        // Waveform dump for EDA Playground / GTKWave
        $dumpfile("circuit_1_waveform.vcd");
        $dumpvars(0, circuit_1_tb);

        $display("==================================================");
        $display("   DSD HOMEWORK 2 - CIRCUIT 1 SIMULATION");
        $display("==================================================");
        $display(" Time | A B C | F");
        $display("------------------");
        $monitor(" %4t | %b %b %b | %b", $time, A, B, C, F);

        // 8 input combinations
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
