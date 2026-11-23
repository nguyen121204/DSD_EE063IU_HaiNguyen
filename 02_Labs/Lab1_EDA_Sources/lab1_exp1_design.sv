// Lab 1 - Experiment 1: All Basic Logic Gates (Dataflow, Behavioral, Gate-Level)
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module allgate_DF (
    input  wire a, b,
    output wire yand, yor, ynot, ynand, ynor, yxor, yxnor
);
    assign yand  = a & b;
    assign yor   = a | b;
    assign ynot  = ~a;
    assign ynand = ~(a & b);
    assign ynor  = ~(a | b);
    assign yxor  = a ^ b;
    assign yxnor = ~(a ^ b);
endmodule
