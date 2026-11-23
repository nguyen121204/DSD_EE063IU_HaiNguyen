// Lab 1 - Experiment 4: 4-bit Ripple Carry Adder (Structural Model)
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module full_adder_cell (
    input  wire a, b, cin,
    output wire s, cout
);
    assign s    = a ^ b ^ cin;
    assign cout = (a & b) | (b & cin) | (a & cin);
endmodule

module rca4_STRU (
    input  wire [3:0] A, B,
    input  wire       Cin,
    output wire [3:0] Sum,
    output wire       Cout
);
    wire c1, c2, c3;
    full_adder_cell fa0 (.a(A[0]), .b(B[0]), .cin(Cin), .s(Sum[0]), .cout(c1));
    full_adder_cell fa1 (.a(A[1]), .b(B[1]), .cin(c1),  .s(Sum[1]), .cout(c2));
    full_adder_cell fa2 (.a(A[2]), .b(B[2]), .cin(c2),  .s(Sum[2]), .cout(c3));
    full_adder_cell fa3 (.a(A[3]), .b(B[3]), .cin(c3),  .s(Sum[3]), .cout(Cout));
endmodule
