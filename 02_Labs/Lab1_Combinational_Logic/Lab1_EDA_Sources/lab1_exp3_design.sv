// Lab 1 - Experiment 3: Full Adder (Dataflow Model)
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module full_adder_DF (
    input  wire a, b, cin,
    output wire sum, cout
);
    assign sum  = a ^ b ^ cin;
    assign cout = (a & b) | (b & cin) | (a & cin);
endmodule
