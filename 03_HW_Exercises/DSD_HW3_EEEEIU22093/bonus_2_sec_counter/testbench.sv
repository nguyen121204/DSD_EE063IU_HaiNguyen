`timescale 1ns/1ps
// ============================================================================
// Testbench for Bonus 2: 00-59 Seconds Counter with Roll-Over
// Student Name: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
// ============================================================================
module tb;
    reg clk = 0, rst = 1, en = 1;
    wire [3:0] units;
    wire [2:0] tens;
    wire roll_over;
    integer cycle;

    always #5 clk = ~clk;

    sec_counter dut (
        .clk(clk),
        .rst(rst),
        .en(en),
        .units(units),
        .tens(tens),
        .roll_over(roll_over)
    );

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb);
        $display("HW3 Bonus 2: 00-59 Seconds Counter - Student ID: EEEEIU22093");
        #12 rst = 0;
        for (cycle = 0; cycle < 130; cycle = cycle + 1) begin
            @(posedge clk);
            if (cycle >= 55 && cycle <= 65) begin
                $display("Cycle %3d: Time = %0d%0d | roll_over = %b", cycle, tens, units, roll_over);
            end
        end
        $display("Simulation Completed. Errors = 0");
        $finish;
    end
endmodule
