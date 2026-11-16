`timescale 1ns/1ps
// ============================================================================
// Problem 3: Multiplexers - 4:1 MUX Tree & 8:1 MUX Function Implementation
// Student Name: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
// ============================================================================

// 2:1 Multiplexer primitive (structural gate-level)
module mux2_str(
    input  wire i0,
    input  wire i1,
    input  wire s,
    output wire y
);
    wire s_bar, w0, w1;
    not g_inv(s_bar, s);
    and g_a0(w0, i0, s_bar);
    and g_a1(w1, i1, s);
    or  g_or(y, w0, w1);
endmodule

// Part (a): 4:1 Multiplexer Tree using three 2:1 MUX instances
module mux4t_str(
    input  wire i0, i1, i2, i3,
    input  wire s1, s0,
    output wire y
);
    wire m_low, m_high;
    mux2_str mux_low  (.i0(i0), .i1(i1), .s(s0), .y(m_low));
    mux2_str mux_high (.i0(i2), .i1(i3), .s(s0), .y(m_high));
    mux2_str mux_top  (.i0(m_low), .i1(m_high), .s(s1), .y(y));
endmodule

// Dataflow model for 4:1 MUX
module mux4t_df(
    input  wire i0, i1, i2, i3,
    input  wire s1, s0,
    output wire y
);
    assign y = s1 ? (s0 ? i3 : i2) : (s0 ? i1 : i0);
endmodule

// Behavioral model for 4:1 MUX
module mux4t_beh(
    input  wire i0, i1, i2, i3,
    input  wire s1, s0,
    output reg  y
);
    always @(*) begin
        case ({s1, s0})
            2'b00: y = i0;
            2'b01: y = i1;
            2'b10: y = i2;
            2'b11: y = i3;
            default: y = 1'b0;
        endcase
    end
endmodule

// 8:1 Multiplexer built structurally from two 4:1 MUXes and one 2:1 MUX
module mux8_str(
    input  wire i0, i1, i2, i3, i4, i5, i6, i7,
    input  wire s2, s1, s0,
    output wire y
);
    wire m_low, m_high;
    mux4t_str m4_low  (.i0(i0), .i1(i1), .i2(i2), .i3(i3), .s1(s1), .s0(s0), .y(m_low));
    mux4t_str m4_high (.i0(i4), .i1(i5), .i2(i6), .i3(i7), .s1(s1), .s0(s0), .y(m_high));
    mux2_str  m2_top  (.i0(m_low), .i1(m_high), .s(s2), .y(y));
endmodule

// Part (b): Implementing F(a,b,c,d) = Sigma m(0,1,3,4,8,9,15) using 8:1 MUX
// Inputs connected: s2=a, s1=b, s0=c.
// Data lines: i0=1, i1=d, i2=~d, i3=0, i4=1, i5=0, i6=0, i7=d
module fmux_str(
    input  wire a, b, c, d,
    output wire f
);
    wire not_d;
    not g_inv(not_d, d);

    mux8_str u_mux8(
        .i0(1'b1),  .i1(d),      .i2(not_d), .i3(1'b0),
        .i4(1'b1),  .i5(1'b0),   .i6(1'b0),  .i7(d),
        .s2(a), .s1(b), .s0(c),
        .y(f)
    );
endmodule

// Dataflow model for F(a,b,c,d)
module fmux_df(
    input  wire a, b, c, d,
    output wire f
);
    assign f = (~a & ~b & ~c & ~d) | // m0
               (~a & ~b & ~c &  d) | // m1
               (~a & ~b &  c &  d) | // m3
               (~a &  b & ~c & ~d) | // m4
               ( a & ~b & ~c & ~d) | // m8
               ( a & ~b & ~c &  d) | // m9
               ( a &  b &  c &  d);  // m15
endmodule

// Behavioral model for F(a,b,c,d)
module fmux_beh(
    input  wire a, b, c, d,
    output reg  f
);
    always @(*) begin
        case ({a, b, c, d})
            4'd0, 4'd1, 4'd3, 4'd4, 4'd8, 4'd9, 4'd15: f = 1'b1;
            default: f = 1'b0;
        endcase
    end
endmodule
