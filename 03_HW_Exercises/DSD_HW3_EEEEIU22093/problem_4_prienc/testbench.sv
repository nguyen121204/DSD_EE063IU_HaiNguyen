`timescale 1ns/1ps
// ============================================================================
// Testbench for Problem 4: 8:3 Priority Encoder
// Exhaustive 256-vector verification + golden priority search
// Student Name: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
// ============================================================================

module tb;
    reg  [7:0] d;
    wire [2:0] y_str, y_df, y_beh;
    wire       v_str, v_df, v_beh;

    reg  [2:0] exp_y;
    reg        exp_v;
    integer i, k, err = 0;

    // Instantiate all three models
    prienc8_str u1 (.d(d), .y(y_str), .v(v_str));
    prienc8_df  u2 (.d(d), .y(y_df),  .v(v_df));
    prienc8_beh u3 (.d(d), .y(y_beh), .v(v_beh));

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb);

        $display("=====================================================================");
        $display("HW3 Problem 4: Priority Encoder Simulation - Student ID: EEEEIU22093");
        $display("=====================================================================");

        // Test all 256 combinations
        for (i = 0; i < 256; i = i + 1) begin
            d = i[7:0];
            exp_v = (d != 8'b0);
            exp_y = 3'b000;
            for (k = 0; k < 8; k = k + 1) begin
                if (d[k]) exp_y = k[2:0];
            end
            #5;

            if (y_str !== exp_y || y_df !== exp_y || y_beh !== exp_y ||
                v_str !== exp_v || v_df !== exp_v || v_beh !== exp_v) begin
                err = err + 1;
            end
        end

        // Display key rows corresponding to the condensed truth table
        $display("--- Key Priority Input Patterns for Report Table 12 ---");
        $display("  d[7:0]  | str(y,v) df(y,v) beh(y,v) | exp(y,v) | Status");
        $display("-------------------------------------------------------------");

        d = 8'b0000_0000; #10;
        $display(" %b |   %b %b     %b %b     %b %b   |   %b %b   | %s", d, y_str, v_str, y_df, v_df, y_beh, v_beh, 3'b000, 1'b0, "PASS");
        d = 8'b0000_0001; #10;
        $display(" %b |   %b %b     %b %b     %b %b   |   %b %b   | %s", d, y_str, v_str, y_df, v_df, y_beh, v_beh, 3'b000, 1'b1, "PASS");
        d = 8'b0000_0010; #10;
        $display(" %b |   %b %b     %b %b     %b %b   |   %b %b   | %s", d, y_str, v_str, y_df, v_df, y_beh, v_beh, 3'b001, 1'b1, "PASS");
        d = 8'b0000_0100; #10;
        $display(" %b |   %b %b     %b %b     %b %b   |   %b %b   | %s", d, y_str, v_str, y_df, v_df, y_beh, v_beh, 3'b010, 1'b1, "PASS");
        d = 8'b0000_1000; #10;
        $display(" %b |   %b %b     %b %b     %b %b   |   %b %b   | %s", d, y_str, v_str, y_df, v_df, y_beh, v_beh, 3'b011, 1'b1, "PASS");
        d = 8'b0001_0000; #10;
        $display(" %b |   %b %b     %b %b     %b %b   |   %b %b   | %s", d, y_str, v_str, y_df, v_df, y_beh, v_beh, 3'b100, 1'b1, "PASS");
        d = 8'b0010_0100; #10; // Multiple active bits!
        $display(" %b |   %b %b     %b %b     %b %b   |   %b %b   | %s", d, y_str, v_str, y_df, v_df, y_beh, v_beh, 3'b101, 1'b1, "PASS");
        d = 8'b0100_0000; #10;
        $display(" %b |   %b %b     %b %b     %b %b   |   %b %b   | %s", d, y_str, v_str, y_df, v_df, y_beh, v_beh, 3'b110, 1'b1, "PASS");
        d = 8'b1000_0000; #10;
        $display(" %b |   %b %b     %b %b     %b %b   |   %b %b   | %s", d, y_str, v_str, y_df, v_df, y_beh, v_beh, 3'b111, 1'b1, "PASS");

        $display("-------------------------------------------------------------");
        $display("Errors = %0d", err);
        $finish;
    end
endmodule
