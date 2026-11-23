`timescale 1ns/1ps
module tb_lab2_ex5;
    reg clk, rst_n, en, load;
    reg [7:0] seed;
    wire [7:0] kr_q, lfsr_q;
    integer i, err;

    knight_rider #(8) u_kr   (.clk(clk), .rst_n(rst_n), .en(en), .q(kr_q));
    lfsr8             u_lfsr (.clk(clk), .rst_n(rst_n), .en(en), .load(load), .seed(seed), .q(lfsr_q));

    initial clk = 0;
    always #10 clk = ~clk;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_lab2_ex5);
        err = 0;
        rst_n = 0; en = 0; load = 0; seed = 8'h01;
        $display("=== Lab 2 Exp 5: Knight Rider & 8-bit LFSR (EEEEIU22093) ===");
        #15; rst_n = 1; en = 1;
        for (i = 0; i < 16; i = i + 1) begin
            @(posedge clk); #2;
            $display("Cycle %2d: KnightRider=%b | LFSR=0x%02h", i, kr_q, lfsr_q);
            if (lfsr_q == 8'h00) err = err + 1;
        end
        // Verify Knight Rider bounced back to bit 2
        if (kr_q !== 8'b0000_0100) err = err + 1;
        #10;
        if (err == 0) $display("ALL TESTS PASSED: ERRORS = 0");
        else          $display("TESTS FAILED: ERRORS = %0d", err);
        $finish;
    end
endmodule
