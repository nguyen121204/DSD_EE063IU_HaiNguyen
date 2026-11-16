`timescale 1ns/1ps
// ============================================================================
// Problem 1: Car Seat-Belt Controller
// Three Models: belt_str (NAND-only), belt_df (assign), belt_beh (always @(*))
// Student Name: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
// ============================================================================

// Model 1: Structural Model using ONLY 2-input and 3-input NAND gates
module belt_str(
    input  wire ign,
    input  wire belt,
    input  wire door,
    output wire alarm,
    output wire ready
);
    wire not_belt, not_door;
    wire w_a1, w_a2;
    wire ready_bar;

    // Inverters constructed from 2-input NAND gates
    nand g_inv_b(not_belt, belt, belt);
    nand g_inv_d(not_door, door, door);

    // Alarm logic: alarm = ign & (~belt | door) = ign & ~belt + ign & door
    // De Morgan: alarm = ~( ~(ign & ~belt) & ~(ign & door) )
    nand g_a1(w_a1, ign, not_belt);
    nand g_a2(w_a2, ign, door);
    nand g_alarm(alarm, w_a1, w_a2);

    // Ready logic: ready = ign & belt & ~door
    // De Morgan: ready = ~( ~(ign & belt & ~door) )
    nand g_r1(ready_bar, ign, belt, not_door);
    nand g_ready(ready, ready_bar, ready_bar);

endmodule

// Model 2: Dataflow Model using continuous assignment
module belt_df(
    input  wire ign,
    input  wire belt,
    input  wire door,
    output wire alarm,
    output wire ready
);
    assign alarm = ign & (~belt | door);
    assign ready = ign & belt & ~door;
endmodule

// Model 3: Behavioral Model using procedural always @(*)
module belt_beh(
    input  wire ign,
    input  wire belt,
    input  wire door,
    output reg  alarm,
    output reg  ready
);
    always @(*) begin
        if (ign) begin
            alarm = (~belt | door);
            ready = (belt & ~door);
        end else begin
            alarm = 1'b0;
            ready = 1'b0;
        end
    end
endmodule
