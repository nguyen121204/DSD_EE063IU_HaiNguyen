// Lab 1 Exp 2: Half Adder
module half_adder_DF (
    input  wire a, b,
    output wire sum, carry
);
    assign sum   = a ^ b;
    assign carry = a & b;
endmodule
