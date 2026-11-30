// DSD Lab 2 - Experiment 5: Knight Rider Bidirectional Shift Register & 8-bit LFSR
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module knight_rider #(parameter N = 8) (
    input  wire         clk, rst_n, en,
    output reg  [N-1:0] q
);
    reg dir;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            q   <= {{(N-1){1'b0}}, 1'b1};
            dir <= 1'b1;
        end else if (en) begin
            if (dir) begin
                if (q[N-1]) begin dir <= 1'b0; q <= q >> 1; end
                else        begin q <= q << 1; end
            end else begin
                if (q[0])   begin dir <= 1'b1; q <= q << 1; end
                else        begin q <= q >> 1; end
            end
        end
    end
endmodule

module lfsr8 (
    input  wire       clk, rst_n, en, load,
    input  wire [7:0] seed,
    output reg  [7:0] q
);
    wire fb = q[7] ^ q[5] ^ q[4] ^ q[3];
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)    q <= 8'h01;
        else if (load) q <= (seed == 8'h00) ? 8'h01 : seed;
        else if (en)   q <= {q[6:0], fb};
    end
endmodule
