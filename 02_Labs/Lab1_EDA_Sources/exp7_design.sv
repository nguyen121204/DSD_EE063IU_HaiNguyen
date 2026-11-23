// Lab 1 Exp 7: 8:1 Mux
module mux4to1_sub (input [3:0] d, input [1:0] sel, output y);
    assign y = d[sel];
endmodule

module mux8to1 (
    input  wire [7:0] d,
    input  wire [2:0] sel,
    output wire       y
);
    wire m_low, m_high;
    mux4to1_sub MUX0 (.d(d[3:0]), .sel(sel[1:0]), .y(m_low));
    mux4to1_sub MUX1 (.d(d[7:4]), .sel(sel[1:0]), .y(m_high));
    assign y = sel[2] ? m_high : m_low;
endmodule
