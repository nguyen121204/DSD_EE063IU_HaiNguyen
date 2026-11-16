// =======================================================
// Circuit 1: F = (A & B & C) | (A & B & ~C) | (~A & C)
// Structural / Gate-level Model
// =======================================================
module circuit_1 (
    input  wire A,
    input  wire B,
    input  wire C,
    output wire F
);
    wire C_not;
    wire A_not;
    wire w1; // A & B & C
    wire w2; // A & B & ~C
    wire w3; // ~A & C

    // Inverter gates
    not g_not_c (C_not, C);
    not g_not_a (A_not, A);

    // AND gates
    and g_and1 (w1, A, B, C);
    and g_and2 (w2, A, B, C_not);
    and g_and3 (w3, A_not, C);

    // 3-input OR gate
    or  g_or (F, w1, w2, w3);

endmodule
