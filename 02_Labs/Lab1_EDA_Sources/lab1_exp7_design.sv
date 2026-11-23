// Lab 1 - Experiment 7: 16:1 Multiplexer (Structural from five 4:1 MUXes)
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module mux4to1_cell (
    input  wire [3:0] d,
    input  wire [1:0] sel,
    output reg        y
);
    always @(*) begin
        case (sel)
            2'b00: y = d[0];
            2'b01: y = d[1];
            2'b10: y = d[2];
            2'b11: y = d[3];
            default: y = 1'b0;
        endcase
    end
endmodule

module mux16to1_STRU (
    input  wire [15:0] d,
    input  wire [3:0]  sel,
    output wire        y
);
    wire [3:0] stage1;
    mux4to1_cell m0 (.d(d[3:0]),   .sel(sel[1:0]), .y(stage1[0]));
    mux4to1_cell m1 (.d(d[7:4]),   .sel(sel[1:0]), .y(stage1[1]));
    mux4to1_cell m2 (.d(d[11:8]),  .sel(sel[1:0]), .y(stage1[2]));
    mux4to1_cell m3 (.d(d[15:12]), .sel(sel[1:0]), .y(stage1[3]));
    mux4to1_cell m4 (.d(stage1),   .sel(sel[3:2]), .y(y));
endmodule
