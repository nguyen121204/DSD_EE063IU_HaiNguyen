`timescale 1ns/1ps
// ============================================================================
// Testbench for Problem 1: Car Seat-Belt Controller
// Exhaustive self-checking testbench across all 8 input combinations
// Student Name: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
// ============================================================================

module tb;
    reg  ign, belt, door;
    wire a_str, r_str;
    wire a_df,  r_df;
    wire a_beh, r_beh;
    reg  exp_alarm, exp_ready;
    integer i, err = 0;

    // Instantiate all three models
    belt_str u1 (.ign(ign), .belt(belt), .door(door), .alarm(a_str), .ready(r_str));
    belt_df  u2 (.ign(ign), .belt(belt), .door(door), .alarm(a_df),  .ready(r_df));
    belt_beh u3 (.ign(ign), .belt(belt), .door(door), .alarm(a_beh), .ready(r_beh));

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb);

        $display("=====================================================================");
        $display("HW3 Problem 1: Seat-belt Controller Simulation - Student ID: EEEEIU22093");
        $display("=====================================================================");
        $display("ign belt door | str(a,r) df(a,r) beh(a,r) | exp(a,r) | Status");
        $display("---------------------------------------------------------------------");

        for (i = 0; i < 8; i = i + 1) begin
            {ign, belt, door} = i[2:0];
            exp_alarm = ign & (~belt | door);
            exp_ready = ign & belt & ~door;
            #10;

            if (a_str !== exp_alarm || r_str !== exp_ready ||
                a_df  !== exp_alarm || r_df  !== exp_ready ||
                a_beh !== exp_alarm || r_beh !== exp_ready) begin
                err = err + 1;
            end

            $display(" %b    %b    %b   |   %b %b     %b %b     %b %b   |   %b %b    | %s",
                     ign, belt, door,
                     a_str, r_str, a_df, r_df, a_beh, r_beh,
                     exp_alarm, exp_ready,
                     (a_str === exp_alarm && r_str === exp_ready &&
                      a_df  === exp_alarm && r_df  === exp_ready &&
                      a_beh === exp_alarm && r_beh === exp_ready) ? "PASS" : "FAIL");
        end

        $display("---------------------------------------------------------------------");
        $display("Errors = %0d", err);
        $finish;
    end
endmodule
