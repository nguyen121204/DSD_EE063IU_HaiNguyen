`timescale 1ns/1ps
// ============================================================================
// Testbench for Problem 5: D-FF with Synchronous Reset and Enable
// Student Name: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
// ============================================================================

module tb;
    reg  d, en, rst, clk = 0;
    wire q_str, q_df, q_beh;
    reg  exp_q = 0;
    integer edge_num, err = 0;

    // 10 ns clock period
    always #5 clk = ~clk;

    // Instantiate all three models
    dffre_str u1 (.d(d), .en(en), .rst(rst), .clk(clk), .q(q_str));
    dffre_df  u2 (.d(d), .en(en), .rst(rst), .clk(clk), .q(q_df));
    dffre_beh u3 (.d(d), .en(en), .rst(rst), .clk(clk), .q(q_beh));

    // Sequence vectors: {rst, en, d}
    reg [2:0] seq [1:8];

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb);

        seq[1] = 3'b101; // Edge 1: rst=1, en=0, d=1 -> q=0
        seq[2] = 3'b011; // Edge 2: rst=0, en=1, d=1 -> q=1
        seq[3] = 3'b000; // Edge 3: rst=0, en=0, d=0 -> q=1 (hold)
        seq[4] = 3'b010; // Edge 4: rst=0, en=1, d=0 -> q=0
        seq[5] = 3'b011; // Edge 5: rst=0, en=1, d=1 -> q=1
        seq[6] = 3'b111; // Edge 6: rst=1, en=1, d=1 -> q=0 (rst priority)
        seq[7] = 3'b001; // Edge 7: rst=0, en=0, d=1 -> q=0 (hold)
        seq[8] = 3'b011; // Edge 8: rst=0, en=1, d=1 -> q=1

        $display("=====================================================================");
        $display("HW3 Problem 5: Synchronous D-FF Simulation - Student ID: EEEEIU22093");
        $display("=====================================================================");
        $display("Edge # | rst en d | q_str q_df q_beh | exp_q | Status");
        $display("-------------------------------------------------------------");

        for (edge_num = 1; edge_num <= 8; edge_num = edge_num + 1) begin
            // Change inputs at falling edge of clock
            @(negedge clk);
            {rst, en, d} = seq[edge_num];

            // Sample and check right after rising edge
            @(posedge clk);
            #1;
            if (rst)
                exp_q = 1'b0;
            else if (en)
                exp_q = d;

            if (q_str !== exp_q || q_df !== exp_q || q_beh !== exp_q)
                err = err + 1;

            $display("   %0d   |  %b   %b  %b |   %b     %b     %b   |   %b   | %s",
                     edge_num, rst, en, d, q_str, q_df, q_beh, exp_q,
                     (q_str === exp_q && q_df === exp_q && q_beh === exp_q) ? "PASS" : "FAIL");
        end

        $display("-------------------------------------------------------------");
        $display("Errors = %0d", err);
        $finish;
    end
endmodule
