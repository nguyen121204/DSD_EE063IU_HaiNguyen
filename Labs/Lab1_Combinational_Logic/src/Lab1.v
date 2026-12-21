// =============================================================================
// Course: EE063IU / EE117IU - Digital System Design Laboratory
// Lab 1 - Experiment 4: 4-bit Ripple Carry Adder on DE2-115 FPGA Board
// Student: Nguyen Hong Hai Nguyen | Student ID: EEEEIU22093
// Top-Level Module: Lab1
// =============================================================================

module Lab1 (
    input  wire [17:0] SW,    // SW[3:0] is A, SW[7:4] is B, SW[8] is Cin
    output wire [8:0]  LEDG,  // LEDG[3:0] is Sum[3:0], LEDG[4] is Cout
    output wire [17:0] LEDR   // Red LEDs monitor switch positions
);
    // Display switch status on Red LEDs
    assign LEDR = SW;

    // Instantiate 4-bit Ripple Carry Adder (Structural Model)
    four_bit_adder_STRU u_rca (
        .A(SW[3:0]),          // Switches 3..0 mapped to 4-bit operand A
        .B(SW[7:4]),          // Switches 7..4 mapped to 4-bit operand B
        .Cin(SW[8]),          // Switch 8 mapped to initial Carry-in
        .Sum(LEDG[3:0]),      // Green LEDs 3..0 display 4-bit Sum
        .Cout(LEDG[4])        // Green LED 4 displays final Carry-out
    );

    // Turn off unused Green LEDs
    assign LEDG[8:5] = 4'b0000;

endmodule

// -----------------------------------------------------------------------------
// Component Module: 4-bit Ripple Carry Adder (Structural Model)
// -----------------------------------------------------------------------------
module four_bit_adder_STRU (
    input  wire [3:0] A,
    input  wire [3:0] B,
    input  wire       Cin,
    output wire [3:0] Sum,
    output wire       Cout
);
    wire c1, c2, c3; // Internal carry propagation wires

    // Cascade four 1-bit full adders
    full_adder_DF FA0 (.a(A[0]), .b(B[0]), .cin(Cin), .s(Sum[0]), .cout(c1));
    full_adder_DF FA1 (.a(A[1]), .b(B[1]), .cin(c1),  .s(Sum[1]), .cout(c2));
    full_adder_DF FA2 (.a(A[2]), .b(B[2]), .cin(c2),  .s(Sum[2]), .cout(c3));
    full_adder_DF FA3 (.a(A[3]), .b(B[3]), .cin(c3),  .s(Sum[3]), .cout(Cout));
endmodule

// -----------------------------------------------------------------------------
// Component Module: 1-bit Full Adder (Dataflow Model)
// -----------------------------------------------------------------------------
module full_adder_DF (
    input  wire a,
    input  wire b,
    input  wire cin,
    output wire s,
    output wire cout
);
    assign s    = a ^ b ^ cin;
    assign cout = (a & b) | (b & cin) | (a & cin);
endmodule