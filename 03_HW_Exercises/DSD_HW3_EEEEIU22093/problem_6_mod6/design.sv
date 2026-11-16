`timescale 1ns/1ps
// ============================================================================
// Problem 6: Mod-6 Synchronous Counter with Enable and Terminal Count
// Three Models: mod6_str (leaf DFFs + gates), mod6_df (assign), mod6_beh (always)
// Student Name: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
// ============================================================================

// Leaf cell DFF with asynchronous active-high reset (from Tutorial Ex. 22)
module dff(
    input  wire d,
    input  wire clk,
    input  wire rst,
    output reg  q
);
    always @(posedge clk or posedge rst) begin
        if (rst) q <= 1'b0;
        else     q <= d;
    end
endmodule

// Model 1: Structural Model using K-map minimal equations + leaf DFF instances
module mod6_str(
    input  wire       clk,
    input  wire       rst,
    input  wire       en,
    output wire [2:0] q,
    output wire       tc
);
    wire not_en, not_q0, not_q1, not_q2;
    wire nxt0, nxt1, nxt2;
    wire w_xor10, w_nxt1;
    wire w_nxt2_a, w_nxt2_b;
    wire [2:0] d;
    wire [2:0] d_en, d_hold;

    not (not_en, en);
    not (not_q0, q[0]);
    not (not_q1, q[1]);
    not (not_q2, q[2]);

    // Next-state logic for counting (when en = 1):
    // Next0 = ~Q0
    buf (nxt0, not_q0);

    // Next1 = ~Q2 & (Q1 ^ Q0)
    xor (w_xor10, q[1], q[0]);
    and (nxt1, not_q2, w_xor10);

    // Next2 = Q2*~Q0 + Q1*Q0
    and (w_nxt2_a, q[2], not_q0);
    and (w_nxt2_b, q[1], q[0]);
    or  (nxt2, w_nxt2_a, w_nxt2_b);

    // Enable logic: Di = en * Nexti + ~en * Qi
    and (d_en[0], en, nxt0);
    and (d_hold[0], not_en, q[0]);
    or  (d[0], d_en[0], d_hold[0]);

    and (d_en[1], en, nxt1);
    and (d_hold[1], not_en, q[1]);
    or  (d[1], d_en[1], d_hold[1]);

    and (d_en[2], en, nxt2);
    and (d_hold[2], not_en, q[2]);
    or  (d[2], d_en[2], d_hold[2]);

    // Instantiate three DFF leaf cells
    dff ff0 (.d(d[0]), .clk(clk), .rst(rst), .q(q[0]));
    dff ff1 (.d(d[1]), .clk(clk), .rst(rst), .q(q[1]));
    dff ff2 (.d(d[2]), .clk(clk), .rst(rst), .q(q[2]));

    // Terminal count: tc = Q2 & ~Q1 & Q0 (active at count 5)
    and (tc, q[2], not_q1, q[0]);
endmodule

// Model 2: Dataflow Model with next-state assign and small register block
module mod6_df(
    input  wire       clk,
    input  wire       rst,
    input  wire       en,
    output reg  [2:0] q,
    output wire       tc
);
    wire [2:0] q_next;
    wire [2:0] inc = (q == 3'd5) ? 3'd0 : (q + 3'd1);

    assign q_next = en ? inc : q;
    assign tc = (q == 3'd5);

    always @(posedge clk or posedge rst) begin
        if (rst) q <= 3'd0;
        else     q <= q_next;
    end
endmodule

// Model 3: Behavioral Model using single procedural clocked always block
module mod6_beh(
    input  wire       clk,
    input  wire       rst,
    input  wire       en,
    output reg  [2:0] q,
    output wire       tc
);
    always @(posedge clk or posedge rst) begin
        if (rst)
            q <= 3'd0;
        else if (en) begin
            if (q == 3'd5)
                q <= 3'd0;
            else
                q <= q + 3'd1;
        end
    end

    assign tc = (q == 3'd5);
endmodule
