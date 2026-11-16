`timescale 1ns/1ps
// ============================================================================
// Bonus 1: BCD-to-7-Segment Decoder (Common Cathode: 1 = segment on)
// Segments: {a, b, c, d, e, f, g}
// Student Name: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
// ============================================================================

module seg7(
    input  wire [3:0] bcd,
    output reg  [6:0] seg,
    output wire       seg_a_df,
    output wire       seg_g_df
);
    // Behavioral implementation covering 0-9 and blanking for 10-15
    always @(*) begin
        case (bcd)
            4'd0: seg = 7'b1111110; // 0: a,b,c,d,e,f
            4'd1: seg = 7'b0110000; // 1: b,c
            4'd2: seg = 7'b1101101; // 2: a,b,d,e,g
            4'd3: seg = 7'b1111001; // 3: a,b,c,d,g
            4'd4: seg = 7'b0110011; // 4: b,c,f,g
            4'd5: seg = 7'b1011011; // 5: a,c,d,f,g
            4'd6: seg = 7'b1011111; // 6: a,c,d,e,f,g
            4'd7: seg = 7'b1110000; // 7: a,b,c
            4'd8: seg = 7'b1111111; // 8: all segments on
            4'd9: seg = 7'b1111011; // 9: a,b,c,d,f,g
            default: seg = 7'b0000000; // 10-15: blank (all off)
        endcase
    end

    // Dataflow assign for segment a and g only (as requested by task)
    wire A = bcd[3], B = bcd[2], C = bcd[1], D = bcd[0];
    assign seg_a_df = (~A & C) | (~A & B & D) | (A & ~B & ~C) | (~B & ~D) | (~A & B & ~D) | (~A & ~B & D);
    assign seg_g_df = (~A & B & ~C) | (~A & ~B & C) | (~A & C & ~D) | (A & ~B & ~C) | (~A & B & ~D);

endmodule
