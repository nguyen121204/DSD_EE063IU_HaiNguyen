`timescale 1ns/1ps
// ============================================================================
// Problem 5: Positive-edge D Flip-Flop with Synchronous Reset and Enable
// Three Models: dffre_str, dffre_df, dffre_beh
// Student Name: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
// ============================================================================

// Leaf cell DFF with NO reset (as required by specification)
module dff(
    input  wire d,
    input  wire clk,
    output reg  q
);
    always @(posedge clk) q <= d;
endmodule

// Model 1: Structural Model (gates for dn = ~rst & (en*d + ~en*q) + leaf DFF)
module dffre_str(
    input  wire d,
    input  wire en,
    input  wire rst,
    input  wire clk,
    output wire q
);
    wire not_rst, not_en, w1, w2, mux_out, dn;

    not g_nr(not_rst, rst);
    not g_ne(not_en, en);
    and g_a1(w1, d, en);
    and g_a2(w2, q, not_en);
    or  g_or(mux_out, w1, w2);
    and g_dn(dn, mux_out, not_rst);

    dff ff_inst (.d(dn), .clk(clk), .q(q));
endmodule

// Model 2: Dataflow Model (assign for next state dn + small register always)
module dffre_df(
    input  wire d,
    input  wire en,
    input  wire rst,
    input  wire clk,
    output reg  q
);
    wire dn;
    assign dn = ~rst & (en ? d : q);

    always @(posedge clk) q <= dn;
endmodule

// Model 3: Behavioral Model (procedural clocked always block with if/else if)
module dffre_beh(
    input  wire d,
    input  wire en,
    input  wire rst,
    input  wire clk,
    output reg  q
);
    always @(posedge clk) begin
        if (rst)
            q <= 1'b0;      // Synchronous reset has highest priority
        else if (en)
            q <= d;         // Load data when enabled
    end
endmodule
