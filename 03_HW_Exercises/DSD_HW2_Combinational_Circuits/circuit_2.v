// =======================================================
// Circuit 2: F = (A & B) & (C | ~C) | (~A & C)
// Structural / Gate-level Model
// =======================================================
module circuit_2 (
    input  wire A,
    input  wire B,
    input  wire C,
    output wire F
);
    wire w1;    // A & B
    wire C_not; // ~C
    wire w2;    // C | ~C
    wire w3;    // (A & B) & (C | ~C)
    wire A_not; // ~A
    wire w4;    // ~A & C

    // Gate instantiations matching schematic
    and g_and1 (w1, A, B);
    not g_not1 (C_not, C);
    or  g_or1  (w2, C, C_not);
    and g_and2 (w3, w1, w2);

    not g_not2 (A_not, A);
    and g_and3 (w4, A_not, C);

    or  g_or2  (F, w3, w4);

endmodule
