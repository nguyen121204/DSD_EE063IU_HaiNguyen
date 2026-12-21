// =============================================================================
// Course: EE063IU / EE117IU - Digital System Design Laboratory
// Lab 1 - Experiment 2: Half Adder Circuit Implementation
// Student: Nguyen Hong Hai Nguyen | Student ID: EEEEIU22093
// Target Device: Altera DE2-115 (Cyclone IV E EP4CE115F29C7)
// =============================================================================

// -----------------------------------------------------------------------------
// 1. DATAFLOW MODEL (Using continuous assignment 'assign')
// -----------------------------------------------------------------------------
module half_adder_DF (
    input  wire a,
    input  wire b,
    output wire s,      // Sum = a ^ b
    output wire Cout    // Carry out = a & b
);
    assign s    = a ^ b;
    assign Cout = a & b;
endmodule

// -----------------------------------------------------------------------------
// 2. BEHAVIORAL MODEL (Using procedural 'always @(*)' block)
// -----------------------------------------------------------------------------
module half_adder_BH (
    input  wire a,
    input  wire b,
    output reg  s,
    output reg  Cout
);
    always @(*) begin
        s    = a ^ b;
        Cout = a & b;
    end
endmodule

// -----------------------------------------------------------------------------
// 3. GATE-LEVEL MODEL (Using Verilog built-in primitives: xor, and)
// -----------------------------------------------------------------------------
module half_adder_GL (
    input  wire a,
    input  wire b,
    output wire s,
    output wire Cout
);
    xor G1 (s,    a, b);   // Primitive XOR gate for Sum
    and G2 (Cout, a, b);   // Primitive AND gate for Carry
endmodule

// =============================================================================
// TRUTH TABLE:
// a (SW[0]) | b (SW[1]) | Sum s (LEDG[0]) | Carry Cout (LEDG[1]) | Arithmetic Meaning
//     0     |     0     |        0        |          0           | 0 + 0 = 0
//     0     |     1     |        1        |          0           | 0 + 1 = 1
//     1     |     0     |        1        |          0           | 1 + 0 = 1
//     1     |     1     |        0        |          1           | 1 + 1 = 2 (binary 10)
// =============================================================================
