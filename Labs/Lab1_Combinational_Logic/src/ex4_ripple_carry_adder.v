// =============================================================================
// Course: EE063IU / EE117IU - Digital System Design Laboratory
// Lab 1 - Experiment 4: 4-bit Ripple Carry Adder Implementation (2 Models)
// Student: Nguyen Hong Hai Nguyen | Student ID: EEEEIU22093
// Target Device: Altera DE2-115 (Cyclone IV E EP4CE115F29C7)
// =============================================================================

// -----------------------------------------------------------------------------
// 1. STRUCTURAL MODEL (Cascading 4 Full Adders with Carry Propagation)
// -----------------------------------------------------------------------------
module four_bit_adder_STRU (
    input  wire [3:0] A,
    input  wire [3:0] B,
    input  wire       Cin,
    output wire [3:0] Sum,
    output wire       Cout
);
    wire c1, c2, c3; // Internal carry propagation wires

    // Bit 0: LSB addition
    full_adder_DF FA0 (.a(A[0]), .b(B[0]), .cin(Cin), .s(Sum[0]), .cout(c1));
    // Bit 1: Receives carry c1
    full_adder_DF FA1 (.a(A[1]), .b(B[1]), .cin(c1),  .s(Sum[1]), .cout(c2));
    // Bit 2: Receives carry c2
    full_adder_DF FA2 (.a(A[2]), .b(B[2]), .cin(c2),  .s(Sum[2]), .cout(c3));
    // Bit 3: MSB addition, outputs final Cout
    full_adder_DF FA3 (.a(A[3]), .b(B[3]), .cin(c3),  .s(Sum[3]), .cout(Cout));
endmodule

// -----------------------------------------------------------------------------
// 2. DATAFLOW MODEL (Using addition operator '+')
// -----------------------------------------------------------------------------
module four_bit_adder_DF (
    input  wire [3:0] A,
    input  wire [3:0] B,
    input  wire       Cin,
    output wire [3:0] Sum,
    output wire       Cout
);
    wire [4:0] temp;
    assign temp = A + B + Cin;
    assign Sum  = temp[3:0];
    assign Cout = temp[4];
endmodule
