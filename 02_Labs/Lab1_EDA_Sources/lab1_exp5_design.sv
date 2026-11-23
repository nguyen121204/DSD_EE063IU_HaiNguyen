// Lab 1 - Experiment 5: 2:1 Multiplexer
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module mux2to1 (
    input  wire d0, d1, sel,
    output wire y
);
    assign y = sel ? d1 : d0;
endmodule
