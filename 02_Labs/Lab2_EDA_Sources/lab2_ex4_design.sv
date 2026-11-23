// DSD Lab 2 - Experiment 4: Tick Generator & Cascaded BCD Stopwatch
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module tick_gen #(parameter integer N = 4) (
    input  wire clk, rst_n,
    output reg  tick
);
    reg [31:0] cnt;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cnt  <= 32'd0;
            tick <= 1'b0;
        end else if (cnt >= N - 1) begin
            cnt  <= 32'd0;
            tick <= 1'b1;
        end else begin
            cnt  <= cnt + 1'b1;
            tick <= 1'b0;
        end
    end
endmodule

module bcd_counter #(parameter [3:0] MAX = 4'd9) (
    input  wire       clk, rst_n, clr, en,
    output reg  [3:0] q,
    output wire       co
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)     q <= 4'd0;
        else if (clr)   q <= 4'd0;
        else if (en) begin
            if (q >= MAX) q <= 4'd0;
            else          q <= q + 1'b1;
        end
    end
    assign co = en && (q >= MAX);
endmodule

module stopwatch_core #(parameter integer TICK_N = 4) (
    input  wire       clk, rst_n, clr, run,
    output wire [3:0] m1, m0, s1, s0,
    output wire       tick
);
    wire c0, c1, c2, c3;
    tick_gen    #(.N(TICK_N))  u_tick (.clk(clk), .rst_n(rst_n), .tick(tick));
    bcd_counter #(.MAX(4'd9))  u_s0   (.clk(clk), .rst_n(rst_n), .clr(clr), .en(tick & run), .q(s0), .co(c0));
    bcd_counter #(.MAX(4'd5))  u_s1   (.clk(clk), .rst_n(rst_n), .clr(clr), .en(c0),         .q(s1), .co(c1));
    bcd_counter #(.MAX(4'd9))  u_m0   (.clk(clk), .rst_n(rst_n), .clr(clr), .en(c1),         .q(m0), .co(c2));
    bcd_counter #(.MAX(4'd5))  u_m1   (.clk(clk), .rst_n(rst_n), .clr(clr), .en(c2),         .q(m1), .co(c3));
endmodule
