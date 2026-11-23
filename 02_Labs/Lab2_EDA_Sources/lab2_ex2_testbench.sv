`timescale 1ns/1ps
module tb_lab2_ex2;
    reg  [3:0] a, b;
    reg  [2:0] op;
    wire [3:0] y;
    wire c, v, z, n;
    integer err;

    alu4 uut (.a(a), .b(b), .op(op), .y(y), .c(c), .v(v), .z(z), .n(n));

    task test_op;
        input [3:0] ta, tb_in;
        input [2:0] top;
        input [3:0] ey;
        input       ec, ev, ez, en;
        begin
            a = ta; b = tb_in; op = top;
            #20;
            $display("op=%b a=%h b=%h -> y=%h flags{N,V,C,Z}=%b%b%b%b", op, a, b, y, n, v, c, z);
            if (y!==ey || c!==ec || v!==ev || z!==ez || n!==en) err = err + 1;
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_lab2_ex2);
        err = 0;
        $display("=== Lab 2 Exp 2: 4-bit ALU with Flags (EEEEIU22093) ===");
        test_op(4'h3, 4'h5, 3'b000, 4'h8, 0, 1, 0, 1); // ADD 3+5=8 (signed ovf +3+5=-8)
        test_op(4'hF, 4'h1, 3'b000, 4'h0, 1, 0, 1, 0); // ADD 15+1=0 C=1 Z=1
        test_op(4'h7, 4'h3, 3'b001, 4'h4, 1, 0, 0, 0); // SUB 7-3=4
        test_op(4'h3, 4'h5, 3'b001, 4'hE, 0, 0, 0, 1); // SUB 3-5=-2 (0xE)
        test_op(4'hA, 4'hC, 3'b010, 4'h8, 0, 0, 0, 1); // AND
        test_op(4'hA, 4'h5, 3'b011, 4'hF, 0, 0, 0, 1); // OR
        test_op(4'hA, 4'hC, 3'b100, 4'h6, 0, 0, 0, 0); // XOR
        test_op(4'hA, 4'h0, 3'b101, 4'h5, 0, 0, 0, 0); // NOT
        test_op(4'h9, 4'h0, 3'b110, 4'h2, 1, 0, 0, 0); // SHL
        test_op(4'h9, 4'h0, 3'b111, 4'h4, 1, 0, 0, 0); // SHR
        #10;
        if (err == 0) $display("ALL TESTS PASSED: ERRORS = 0");
        else          $display("TESTS FAILED: ERRORS = %0d", err);
        $finish;
    end
endmodule
