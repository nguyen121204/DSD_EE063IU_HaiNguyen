`timescale 1ns/1ps
module tb_lab3_ex5;
    reg clk, rst_n, rec_en, play_en, store, tick;
    reg [7:0] sw_in;
    wire [7:0] led_out;
    wire [3:0] length, addr;
    wire [1:0] mode;
    reg [7:0] expected [0:3];
    integer i, err;

    pattern_recorder uut (
        .clk(clk), .rst_n(rst_n),
        .rec_en(rec_en), .play_en(play_en), .store(store), .tick(tick),
        .sw_in(sw_in), .led_out(led_out), .length(length), .addr(addr), .mode(mode)
    );

    initial clk = 0;
    always #10 clk = ~clk;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_lab3_ex5);
        err = 0;
        expected[0] = 8'h20; expected[1] = 8'h93; expected[2] = 8'hA5; expected[3] = 8'h5A;
        rst_n = 0; rec_en = 0; play_en = 0; store = 0; tick = 0; sw_in = 8'h00;
        $display("=== Lab 3 Exp 5: RAM Pattern Recorder & Player (EEEEIU22093) ===");
        #25; rst_n = 1;
        // Enter REC mode
        @(negedge clk); rec_en = 1;
        @(posedge clk); #2;
        // Record 4 bytes: 20, 93, A5, 5A
        for (i = 0; i < 4; i = i + 1) begin
            @(negedge clk); sw_in = expected[i]; store = 1;
            @(posedge clk); #2;
            $display("REC  [%0d]: wrote 0x%02h (length=%0d)", i, sw_in, length);
            @(negedge clk); store = 0;
            @(posedge clk);
        end
        // Exit REC -> IDLE -> Enter PLAY
        @(negedge clk); rec_en = 0; sw_in = 8'h00;
        @(posedge clk); #2;
        @(negedge clk); play_en = 1;
        @(posedge clk); #2; // mode <= PLAY, addr <= 0
        // Replay and verify all 4 bytes
        for (i = 0; i < 4; i = i + 1) begin
            @(posedge clk); #2; // synchronous RAM read at current addr
            $display("PLAY [%0d]: addr=%0d read=0x%02h (exp=0x%02h)", i, addr, led_out, expected[i]);
            if (led_out !== expected[i]) err = err + 1;
            @(negedge clk); tick = 1;
            @(posedge clk); #2;
            @(negedge clk); tick = 0;
        end
        #20;
        if (err == 0) $display("ALL TESTS PASSED: ERRORS = 0");
        else          $display("TESTS FAILED: ERRORS = %0d", err);
        $finish;
    end
endmodule
