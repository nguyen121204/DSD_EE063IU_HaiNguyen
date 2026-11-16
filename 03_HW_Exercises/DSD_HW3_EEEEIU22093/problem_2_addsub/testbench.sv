`timescale 1ns/1ps
// ============================================================================
// Testbench for Problem 2: 4-Bit Adder / Subtractor
// Exhaustive 512-vector test and target table vector verification
// Student Name: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
// ============================================================================

module tb;
    reg  [3:0] a, b;
    reg        m;
    wire [3:0] s_str, s_df, s_beh;
    wire       cout_str, cout_df, cout_beh;
    wire       ovf_str,  ovf_df,  ovf_beh;

    reg  [3:0] exp_s;
    reg        exp_cout, exp_ovf;
    reg  [4:0] exp_sum_ext;
    integer i_a, i_b, i_m, err = 0;

    // Instantiate all three models
    addsub_str u1 (.a(a), .b(b), .m(m), .s(s_str), .cout(cout_str), .ovf(ovf_str));
    addsub_df  u2 (.a(a), .b(b), .m(m), .s(s_df),  .cout(cout_df),  .ovf(ovf_df));
    addsub_beh u3 (.a(a), .b(b), .m(m), .s(s_beh), .cout(cout_beh), .ovf(ovf_beh));

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb);

        $display("=====================================================================");
        $display("HW3 Problem 2: 4-Bit Adder/Subtractor - Student ID: EEEEIU22093");
        $display("=====================================================================");

        // Test all 512 combinations of a, b, m
        for (i_m = 0; i_m < 2; i_m = i_m + 1) begin
            for (i_a = 0; i_a < 16; i_a = i_a + 1) begin
                for (i_b = 0; i_b < 16; i_b = i_b + 1) begin
                    a = i_a[3:0];
                    b = i_b[3:0];
                    m = i_m[0];

                    exp_sum_ext = a + (b ^ {4{m}}) + m;
                    exp_s = exp_sum_ext[3:0];
                    exp_cout = exp_sum_ext[4];
                    exp_ovf = (a[3] == (b[3] ^ m)) && (exp_s[3] != a[3]);
                    #5;

                    if (s_str !== exp_s || s_df !== exp_s || s_beh !== exp_s ||
                        cout_str !== exp_cout || cout_df !== exp_cout || cout_beh !== exp_cout ||
                        ovf_str !== exp_ovf || ovf_df !== exp_ovf || ovf_beh !== exp_ovf) begin
                        err = err + 1;
                    end
                end
            end
        end

        // Display the specific rows requested in Table 8
        $display("--- Displaying Specific Target Vectors for Report Table 8 ---");
        $display("  a   b  m | s(bin) cout ovf | Signed Meaning");
        $display("-------------------------------------------------------------");

        // Row 1: 5, 3, m=0
        a = 4'd5; b = 4'd3; m = 1'b0; #10;
        $display("%2d  %2d  %b |  %b     %b    %b  | 5 + 3 = 8 (Signed Overflow! wraps to -8)", a, b, m, s_str, cout_str, ovf_str);

        // Row 2: 7, 2, m=1
        a = 4'd7; b = 4'd2; m = 1'b1; #10;
        $display("%2d  %2d  %b |  %b     %b    %b  | 7 - 2 = 5 (Correct, cout=1 no borrow)", a, b, m, s_str, cout_str, ovf_str);

        // Row 3: 3, 5, m=1
        a = 4'd3; b = 4'd5; m = 1'b1; #10;
        $display("%2d  %2d  %b |  %b     %b    %b  | 3 - 5 = -2 (Correct, cout=0 borrow)", a, b, m, s_str, cout_str, ovf_str);

        // Row 4: 8 (= -8), 1, m=1
        a = 4'd8; b = 4'd1; m = 1'b1; #10;
        $display("%2d  %2d  %b |  %b     %b    %b  | -8 - 1 = -9 (Signed Overflow! wraps to +7)", a, b, m, s_str, cout_str, ovf_str);

        // Row 5: 15 (= -1), 1, m=0
        a = 4'd15; b = 4'd1; m = 1'b0; #10;
        $display("%2d  %2d  %b |  %b     %b    %b  | -1 + 1 = 0 (Correct, carry out cout=1)", a, b, m, s_str, cout_str, ovf_str);

        // Row 6: 6, 6, m=1
        a = 4'd6; b = 4'd6; m = 1'b1; #10;
        $display("%2d  %2d  %b |  %b     %b    %b  | 6 - 6 = 0 (Correct, cout=1 no borrow)", a, b, m, s_str, cout_str, ovf_str);

        $display("-------------------------------------------------------------");
        $display("Errors = %0d", err);
        $finish;
    end
endmodule
