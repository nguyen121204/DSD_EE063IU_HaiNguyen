// =============================================================================
// Course: EE063IU / EE117IU - Digital System Design Laboratory
// Lab 1 - Experiment 1: Implementation of All Basic Logic Gates
// Student: Nguyen Hong Hai Nguyen | Student ID: EEEEIU22093
// Target Device: Altera DE2-115 (Cyclone IV E EP4CE115F29C7)
// =============================================================================

// -----------------------------------------------------------------------------
// 1. DATAFLOW MODEL (Using continuous assignment 'assign')
// -----------------------------------------------------------------------------
module allgate_DF (
    input  wire a,
    input  wire b,
    output wire yand,
    output wire yor,
    output wire ynot,
    output wire ynand,
    output wire ynor,
    output wire yxor,
    output wire yxnor
);
    assign yand  = a & b;       // AND gate
    assign yor   = a | b;       // OR gate
    assign ynot  = ~a;          // NOT gate (inverts a)
    assign ynand = ~(a & b);    // NAND gate
    assign ynor  = ~(a | b);    // NOR gate
    assign yxor  = a ^ b;       // XOR gate
    assign yxnor = ~(a ^ b);    // XNOR gate
endmodule

// -----------------------------------------------------------------------------
// 2. BEHAVIORAL MODEL (Using procedural 'always @(*)' block)
// -----------------------------------------------------------------------------
module allgate_BH (
    input  wire a,
    input  wire b,
    output reg  yand,
    output reg  yor,
    output reg  ynot,
    output reg  ynand,
    output reg  ynor,
    output reg  yxor,
    output reg  yxnor
);
    always @(*) begin
        yand  = a & b;
        yor   = a | b;
        ynot  = ~a;
        ynand = ~(a & b);
        ynor  = ~(a | b);
        yxor  = a ^ b;
        yxnor = ~(a ^ b);
    end
endmodule

// -----------------------------------------------------------------------------
// 3. GATE-LEVEL MODEL (Using Verilog built-in gate primitives)
// Note: In primitive syntax, the output is always the FIRST argument: gate_name (out, in1, in2, ...)
// -----------------------------------------------------------------------------
module allgate_GL (
    input  wire a,
    input  wire b,
    output wire yand,
    output wire yor,
    output wire ynot,
    output wire ynand,
    output wire ynor,
    output wire yxor,
    output wire yxnor
);
    and  G1 (yand,  a, b);
    or   G2 (yor,   a, b);
    not  G3 (ynot,  a);
    nand G4 (ynand, a, b);
    nor  G5 (ynor,  a, b);
    xor  G6 (yxor,  a, b);
    xnor G7 (yxnor, a, b);
endmodule
