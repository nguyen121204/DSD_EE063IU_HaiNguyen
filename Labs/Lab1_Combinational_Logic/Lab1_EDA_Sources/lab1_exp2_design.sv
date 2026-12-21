// Lab 1 - Experiment 2: Half Adder (Dataflow Model)
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module half_adder_DF (
    input  wire a, b,
    output wire sum, carry
);
    assign sum   = a ^ b;
    assign carry = a & b;
endmodule
