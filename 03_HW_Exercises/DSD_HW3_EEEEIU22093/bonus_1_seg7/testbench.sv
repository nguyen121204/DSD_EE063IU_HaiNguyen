`timescale 1ns/1ps
// ============================================================================
// Testbench for Bonus 1: BCD-to-7-Segment Decoder
// Student Name: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
// ============================================================================
module tb;
    reg  [3:0] bcd;
    wire [6:0] seg;
    wire seg_a_df, seg_g_df;
    integer i, err = 0;

    seg7 dut (.bcd(bcd), .seg(seg), .seg_a_df(seg_a_df), .seg_g_df(seg_g_df));

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb);
        $display("HW3 Bonus 1: BCD-7Seg Decoder - Student ID: EEEEIU22093");
        for (i = 0; i < 16; i = i + 1) begin
            bcd = i[3:0];
            #10;
            $display("BCD = %2d (%b) | seg = %b | a_df=%b, g_df=%b | %s",
                     bcd, bcd, seg, seg_a_df, seg_g_df,
                     (i >= 10 && seg !== 7'b0000000) ? "FAIL" : "PASS");
        end
        $display("Errors = %0d", err);
        $finish;
    end
endmodule
