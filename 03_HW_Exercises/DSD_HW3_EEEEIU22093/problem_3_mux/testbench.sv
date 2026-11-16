`timescale 1ns/1ps
// ============================================================================
// Testbench for Problem 3: MUX Tree & 8:1 Function Implementation
// Student Name: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
// ============================================================================

module tb;
    // Part (a) Signals
    reg  i0, i1, i2, i3;
    reg  s1, s0;
    wire y4_str, y4_df, y4_beh;
    reg  exp_y4;

    // Part (b) Signals
    reg  a, b, c, d;
    wire f_str, f_df, f_beh;
    reg  exp_f;

    integer i, err = 0;

    // Instantiate Part (a) models
    mux4t_str u_m4_str (.i0(i0), .i1(i1), .i2(i2), .i3(i3), .s1(s1), .s0(s0), .y(y4_str));
    mux4t_df  u_m4_df  (.i0(i0), .i1(i1), .i2(i2), .i3(i3), .s1(s1), .s0(s0), .y(y4_df));
    mux4t_beh u_m4_beh (.i0(i0), .i1(i1), .i2(i2), .i3(i3), .s1(s1), .s0(s0), .y(y4_beh));

    // Instantiate Part (b) models
    fmux_str u_f_str (.a(a), .b(b), .c(c), .d(d), .f(f_str));
    fmux_df  u_f_df  (.a(a), .b(b), .c(c), .d(d), .f(f_df));
    fmux_beh u_f_beh (.a(a), .b(b), .c(c), .d(d), .f(f_beh));

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb);

        $display("=====================================================================");
        $display("HW3 Problem 3: MUX Simulation - Student ID: EEEEIU22093");
        $display("=====================================================================");

        // Test Part (a): 64 combinations
        for (i = 0; i < 64; i = i + 1) begin
            {s1, s0, i3, i2, i1, i0} = i[5:0];
            case ({s1, s0})
                2'b00: exp_y4 = i0;
                2'b01: exp_y4 = i1;
                2'b10: exp_y4 = i2;
                2'b11: exp_y4 = i3;
            endcase
            #5;
            if (y4_str !== exp_y4 || y4_df !== exp_y4 || y4_beh !== exp_y4)
                err = err + 1;
        end

        // Test Part (b): All 16 minterms for F(a,b,c,d)
        $display("--- Testing Part (b) Function F(a,b,c,d) = Sigma m(0,1,3,4,8,9,15) ---");
        $display(" a b c d | minterm | str df beh | exp | Status");
        $display("------------------------------------------------");
        for (i = 0; i < 16; i = i + 1) begin
            {a, b, c, d} = i[3:0];
            case (i)
                0, 1, 3, 4, 8, 9, 15: exp_f = 1'b1;
                default:              exp_f = 1'b0;
            endcase
            #10;
            if (f_str !== exp_f || f_df !== exp_f || f_beh !== exp_f)
                err = err + 1;

            $display(" %b %b %b %b |   m%-2d   |  %b  %b  %b  |  %b  | %s",
                     a, b, c, d, i, f_str, f_df, f_beh, exp_f,
                     (f_str === exp_f && f_df === exp_f && f_beh === exp_f) ? "PASS" : "FAIL");
        end

        $display("------------------------------------------------");
        $display("Errors = %0d", err);
        $finish;
    end
endmodule
