`timescale 1ns/1ps
module tb_lab1_exp4;
    reg [3:0] A, B;
    reg Cin;
    wire [3:0] Sum;
    wire Cout;
    integer err;

    rca4_STRU uut (.A(A), .B(B), .Cin(Cin), .Sum(Sum), .Cout(Cout));

    task check_case;
        input [3:0] ta, tb_in;
        input       tcin;
        begin
            A = ta; B = tb_in; Cin = tcin;
            #20;
            $display("A=%2d B=%2d Cin=%b -> Sum=%2d Cout=%b (Total=%2d)", A, B, Cin, Sum, Cout, {Cout, Sum});
            if ({Cout, Sum} !== (A + B + Cin)) err = err + 1;
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_lab1_exp4);
        err = 0;
        $display("=== Lab 1 Exp 4: 4-bit Ripple Carry Adder (EEEEIU22093) ===");
        check_case(4'd0,  4'd0,  1'b0);
        check_case(4'd3,  4'd5,  1'b0); // Board Case 1: 3 + 5 = 8
        check_case(4'd7,  4'd9,  1'b0); // 7 + 9 = 16
        check_case(4'd15, 4'd1,  1'b0); // Board Case 2: 15 + 1 = 16
        check_case(4'd12, 4'd15, 1'b1); // 12 + 15 + 1 = 28
        check_case(4'd15, 4'd15, 1'b1); // Max: 31
        #10;
        if (err == 0) $display("ALL TESTS PASSED: ERRORS = 0");
        else          $display("TESTS FAILED: ERRORS = %0d", err);
        $finish;
    end
endmodule
