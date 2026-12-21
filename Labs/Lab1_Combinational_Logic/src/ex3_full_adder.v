// =============================================================================
// Course: EE063IU / EE117IU - Digital System Design Laboratory
// Lab 1 - Experiment 3: Full Adder Circuit Implementation (3 Models)
// Student: Nguyen Hong Hai Nguyen | Student ID: EEEEIU22093
// Target Device: Altera DE2-115 (Cyclone IV E EP4CE115F29C7)
// =============================================================================

// -----------------------------------------------------------------------------
// 1. DATAFLOW MODEL (Continuous Assignment)
// -----------------------------------------------------------------------------
module full_adder_DF (
    input  wire a,
    input  wire b,
    input  wire cin,
    output wire s,      // Sum = a ^ b ^ cin
    output wire cout    // Carry out = (a & b) | (b & cin) | (a & cin)
);
    assign s    = a ^ b ^ cin;
    assign cout = (a & b) | (b & cin) | (a & cin);
endmodule

// -----------------------------------------------------------------------------
// 2. BEHAVIORAL MODEL (Using truth table in procedural block)
// -----------------------------------------------------------------------------
module full_adder_BH (
    input  wire a,
    input  wire b,
    input  wire cin,
    output reg  s,
    output reg  cout
);
    always @(*) begin
        case ({a, b, cin})
            3'b000: {cout, s} = 2'b00;  // 0 + 0 + 0 = 0
            3'b001: {cout, s} = 2'b01;  // 0 + 0 + 1 = 1
            3'b010: {cout, s} = 2'b01;  // 0 + 1 + 0 = 1
            3'b011: {cout, s} = 2'b10;  // 0 + 1 + 1 = 2 (Sum 0, Carry 1)
            3'b100: {cout, s} = 2'b01;  // 1 + 0 + 0 = 1
            3'b101: {cout, s} = 2'b10;  // 1 + 0 + 1 = 2 (Sum 0, Carry 1)
            3'b110: {cout, s} = 2'b10;  // 1 + 1 + 0 = 2 (Sum 0, Carry 1)
            3'b111: {cout, s} = 2'b11;  // 1 + 1 + 1 = 3 (Sum 1, Carry 1)
        endcase
    end
endmodule

// -----------------------------------------------------------------------------
// 3. STRUCTURAL MODEL (Built from Two Half Adders and One OR gate)
// -----------------------------------------------------------------------------
module full_adder_STRU (
    input  wire a,
    input  wire b,
    input  wire cin,
    output wire s,
    output wire cout
);
    wire s1, c1, c2;

    // First Half Adder adds a and b
    half_adder_DF HA1 (.a(a),  .b(b),   .s(s1), .Cout(c1));
    // Second Half Adder adds intermediate sum s1 and cin
    half_adder_DF HA2 (.a(s1), .b(cin), .s(s),  .Cout(c2));
    // OR gate combines carries
    assign cout = c1 | c2;
endmodule
