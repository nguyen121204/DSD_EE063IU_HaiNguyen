// DSD Lab 2 - Experiment 3: Latch vs Async/Sync DFF vs Register with Enable
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module d_latch (input wire g, input wire d, output reg q);
    always @(*) begin
        if (g) q = d;
    end
endmodule

module dff_async (input wire clk, input wire rst_n, input wire d, output reg q);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) q <= 1'b0;
        else        q <= d;
    end
endmodule

module dff_sync (input wire clk, input wire rst_n, input wire d, output reg q);
    always @(posedge clk) begin
        if (!rst_n) q <= 1'b0;
        else        q <= d;
    end
endmodule

module reg_en #(parameter N = 8) (
    input  wire         clk, rst_n, en,
    input  wire [N-1:0] d,
    output reg  [N-1:0] q
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)  q <= {N{1'b0}};
        else if (en) q <= d;
    end
endmodule
