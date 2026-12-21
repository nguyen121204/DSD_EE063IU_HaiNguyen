// =============================================================================
// DSD LAB 1 - EXPERIMENTS 5, 6, 7: MULTIPLEXERS (2:1, 4:1, 16:1)
// Student: Nguyen Hong Hai Nguyen (EEEEIU22093) - EE063IU
// =============================================================================

// -----------------------------------------------------------------------------
// EXPERIMENT 5: 2:1 MULTIPLEXER
// -----------------------------------------------------------------------------
module mux21_DF (
    input  wire i0, i1, sel,
    output wire y
);
    assign y = sel ? i1 : i0;
endmodule

module mux21_BH (
    input  wire i0, i1, sel,
    output reg  y
);
    always @(*) begin
        if (sel) y = i1;
        else     y = i0;
    end
endmodule

module mux21_GL (
    input  wire i0, i1, sel,
    output wire y
);
    wire nsel, w0, w1;
    not G1 (nsel, sel);
    and G2 (w0, i0, nsel);
    and G3 (w1, i1, sel);
    or  G4 (y,  w0, w1);
endmodule

// -----------------------------------------------------------------------------
// EXPERIMENT 6: 4:1 MULTIPLEXER
// -----------------------------------------------------------------------------
module mux41_DF (
    input  wire [3:0] in,
    input  wire [1:0] s,
    output wire       y
);
    assign y = s[1] ? (s[0] ? in[3] : in[2]) : (s[0] ? in[1] : in[0]);
endmodule

module mux41_BH (
    input  wire [3:0] in,
    input  wire [1:0] s,
    output reg        y
);
    always @(*) begin
        case (s)
            2'b00: y = in[0];
            2'b01: y = in[1];
            2'b10: y = in[2];
            2'b11: y = in[3];
            default: y = 1'b0;
        endcase
    end
endmodule

module mux41_STRU (
    input  wire [3:0] in,
    input  wire [1:0] s,
    output wire       y
);
    wire m0, m1;
    mux21_DF M0 (.i0(in[0]), .i1(in[1]), .sel(s[0]), .y(m0));
    mux21_DF M1 (.i0(in[2]), .i1(in[3]), .sel(s[0]), .y(m1));
    mux21_DF M2 (.i0(m0),    .i1(m1),    .sel(s[1]), .y(y));
endmodule

// -----------------------------------------------------------------------------
// EXPERIMENT 7: 16:1 MULTIPLEXER TREE (FROM FIVE 4:1 MUXES)
// -----------------------------------------------------------------------------
module mux161_STRU (
    input  wire [15:0] W,     // 16 ngõ vào dữ liệu
    input  wire [3:0]  S,     // 4 bit chọn kênh
    output wire        F      // Ngõ ra
);
    wire [3:0] m;

    // Tầng 1: 4 bộ MUX 4:1 chọn theo 2 bit thấp S[1:0]
    mux41_BH M0 (.in(W[3:0]),   .s(S[1:0]), .y(m[0]));
    mux41_BH M1 (.in(W[7:4]),   .s(S[1:0]), .y(m[1]));
    mux41_BH M2 (.in(W[11:8]),  .s(S[1:0]), .y(m[2]));
    mux41_BH M3 (.in(W[15:12]), .s(S[1:0]), .y(m[3]));

    // Tầng 2: 1 bộ MUX 4:1 chọn theo 2 bit cao S[3:2]
    mux41_BH M4 (.in(m[3:0]),   .s(S[3:2]), .y(F));
endmodule
