`timescale 1ns/1ps
// ============================================================================
// Bonus 2: 00-59 Seconds Counter (Cascaded BCD Mod-10 Units + Mod-6 Tens)
// Student Name: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
// ============================================================================

// BCD Mod-10 Units Counter (0-9)
module bcd_beh(
    input  wire clk,
    input  wire rst,
    input  wire en,
    output reg  [3:0] q,
    output wire tc
);
    always @(posedge clk or posedge rst) begin
        if (rst)
            q <= 4'd0;
        else if (en) begin
            if (q == 4'd9)
                q <= 4'd0;
            else
                q <= q + 4'd1;
        end
    end
    assign tc = (q == 4'd9);
endmodule

// Mod-6 Tens Counter (0-5)
module mod6_beh_sec(
    input  wire clk,
    input  wire rst,
    input  wire en,
    output reg  [2:0] q,
    output wire tc
);
    always @(posedge clk or posedge rst) begin
        if (rst)
            q <= 3'd0;
        else if (en) begin
            if (q == 3'd5)
                q <= 3'd0;
            else
                q <= q + 3'd1;
        end
    end
    assign tc = (q == 3'd5);
endmodule

// Top-level 00-59 Seconds Counter
module sec_counter(
    input  wire clk,
    input  wire rst,
    input  wire en,
    output wire [3:0] units,
    output wire [2:0] tens,
    output wire roll_over
);
    wire units_tc;
    wire tens_en = en & units_tc;

    bcd_beh u_units (
        .clk(clk),
        .rst(rst),
        .en(en),
        .q(units),
        .tc(units_tc)
    );

    mod6_beh_sec u_tens (
        .clk(clk),
        .rst(rst),
        .en(tens_en),
        .q(tens),
        .tc()
    );

    assign roll_over = (tens == 3'd5 && units == 4'd9);
endmodule
