// =======================================================
// Circuit 3: F = (A & B) | (~A & C)
// Structural / Gate-level Model
// =======================================================
module circuit_3 (
    input  wire A,
    input  wire B,
    input  wire C,
    output wire F
);
    wire w1;    // A & B
    wire A_not; // ~A
    wire w2;    // ~A & C

    // Gate instantiations matching schematic
    and g_and1 (w1, A, B);
    not g_not  (A_not, A);
    and g_and2 (w2, A_not, C);

    or  g_or   (F, w1, w2);

endmodule
