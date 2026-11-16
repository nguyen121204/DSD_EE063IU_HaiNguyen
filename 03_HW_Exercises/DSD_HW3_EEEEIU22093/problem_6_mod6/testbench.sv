`timescale 1ns/1ps
// ============================================================================
// Testbench for Problem 6: Mod-6 Counter with Enable and Terminal Count
// Runs 20 clock cycles, tests enable pause, compares 3 models with reference
// Student Name: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
// ============================================================================

module tb;
    reg        clk = 0, rst = 1, en = 0;
    wire [2:0] q_str, q_df, q_beh;
    wire       tc_str, tc_df, tc_beh;

    reg  [2:0] exp_q;
    reg        exp_tc;
    integer n, err = 0;

    // 10 ns clock period
    always #5 clk = ~clk;

    // Reference model
    always @(posedge clk or posedge rst) begin
        if (rst)
            exp_q <= 3'd0;
        else if (en)
            exp_q <= (exp_q == 3'd5) ? 3'd0 : (exp_q + 3'd1);
    end

    always @(*) exp_tc = (exp_q == 3'd5);

    // Instantiate all three models
    mod6_str u1 (.clk(clk), .rst(rst), .en(en), .q(q_str), .tc(tc_str));
    mod6_df  u2 (.clk(clk), .rst(rst), .en(en), .q(q_df),  .tc(tc_df));
    mod6_beh u3 (.clk(clk), .rst(rst), .en(en), .q(q_beh), .tc(tc_beh));

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb);

        $display("=====================================================================");
        $display("HW3 Problem 6: Mod-6 Counter Simulation - Student ID: EEEEIU22093");
        $display("=====================================================================");
        $display(" Time  Cycle | en | q_str q_df q_beh | tc | exp(q,tc) | Status");
        $display("-------------------------------------------------------------");

        // Release reset at 12 ns
        #12 rst = 0;

        for (n = 0; n < 20; n = n + 1) begin
            // Change enable while clock is low; pause counter during cycles 7 and 8
            @(negedge clk);
            en = (n != 7 && n != 8);

            // Check right after rising clock edge
            @(posedge clk);
            #1;
            if (q_str !== exp_q || q_df !== exp_q || q_beh !== exp_q ||
                tc_str !== exp_tc || tc_df !== exp_tc || tc_beh !== exp_tc) begin
                err = err + 1;
            end

            $display("%4t    %2d   | %b  |   %0d    %0d    %0d   |  %b |   %0d   %b   | %s",
                     $time, n, en, q_str, q_df, q_beh, tc_str, exp_q, exp_tc,
                     (q_str === exp_q && q_df === exp_q && q_beh === exp_q &&
                      tc_str === exp_tc && tc_df === exp_tc && tc_beh === exp_tc) ? "PASS" : "FAIL");
        end

        $display("-------------------------------------------------------------");
        $display("Errors = %0d", err);
        $finish;
    end
endmodule
