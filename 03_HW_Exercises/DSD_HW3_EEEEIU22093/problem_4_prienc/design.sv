`timescale 1ns/1ps
// ============================================================================
// Problem 4: 8:3 Priority Encoder with Valid Output
// Three Models: prienc8_str (gates), prienc8_df (assign), prienc8_beh (if/else)
// Student Name: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
// ============================================================================

// Model 1: Structural Model with gate primitives only
module prienc8_str(
    input  wire [7:0] d,
    output wire [2:0] y,
    output wire       v
);
    wire nd6, nd5, nd4, nd2;
    wire w_y1_a, w_y1_b;
    wire w_y0_a, w_y0_b, w_y0_c;

    not (nd6, d[6]);
    not (nd5, d[5]);
    not (nd4, d[4]);
    not (nd2, d[2]);

    // v = d7 | d6 | d5 | d4 | d3 | d2 | d1 | d0
    or g_v(v, d[7], d[6], d[5], d[4], d[3], d[2], d[1], d[0]);

    // y2 = d7 | d6 | d5 | d4
    or g_y2(y[2], d[7], d[6], d[5], d[4]);

    // y1 = d7 | d6 | (~d5 & ~d4 & d3) | (~d5 & ~d4 & d2)
    and g_y1_1(w_y1_a, nd5, nd4, d[3]);
    and g_y1_2(w_y1_b, nd5, nd4, d[2]);
    or  g_y1(y[1], d[7], d[6], w_y1_a, w_y1_b);

    // y0 = d7 | (~d6 & d5) | (~d6 & ~d4 & d3) | (~d6 & ~d4 & ~d2 & d1)
    and g_y0_1(w_y0_a, nd6, d[5]);
    and g_y0_2(w_y0_b, nd6, nd4, d[3]);
    and g_y0_3(w_y0_c, nd6, nd4, nd2, d[1]);
    or  g_y0(y[0], d[7], w_y0_a, w_y0_b, w_y0_c);
endmodule

// Model 2: Dataflow Model using assign statements
module prienc8_df(
    input  wire [7:0] d,
    output wire [2:0] y,
    output wire       v
);
    assign v = |d;
    assign y[2] = d[7] | d[6] | d[5] | d[4];
    assign y[1] = d[7] | d[6] | (~d[5] & ~d[4] & (d[3] | d[2]));
    assign y[0] = d[7] | (~d[6] & d[5]) | (~d[6] & ~d[4] & d[3]) | (~d[6] & ~d[4] & ~d[2] & d[1]);
endmodule

// Model 3: Behavioral Model using priority if-else if chain
module prienc8_beh(
    input  wire [7:0] d,
    output reg  [2:0] y,
    output reg        v
);
    always @(*) begin
        v = 1'b1;
        if      (d[7]) y = 3'b111;
        else if (d[6]) y = 3'b110;
        else if (d[5]) y = 3'b101;
        else if (d[4]) y = 3'b100;
        else if (d[3]) y = 3'b011;
        else if (d[2]) y = 3'b010;
        else if (d[1]) y = 3'b001;
        else if (d[0]) y = 3'b000;
        else begin
            y = 3'b000;
            v = 1'b0;
        end
    end
endmodule
