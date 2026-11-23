// DSD Lab 3 - Experiment 2: Overlapping "1011" Sequence Detector (Moore & Mealy)
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module det1011_moore (
    input  wire clk, rst_n, en, din,
    output wire match,
    output reg  [2:0] state
);
    localparam S0=3'd0, S1=3'd1, S2=3'd2, S3=3'd3, S4=3'd4;
    reg [2:0] next_st;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) state <= S0;
        else if (en) state <= next_st;
    end
    always @(*) begin
        case (state)
            S0: next_st = din ? S1 : S0;
            S1: next_st = din ? S1 : S2;
            S2: next_st = din ? S3 : S0;
            S3: next_st = din ? S4 : S2;
            S4: next_st = din ? S1 : S2; // overlap: trailing "1"
            default: next_st = S0;
        endcase
    end
    assign match = (state == S4);
endmodule

module det1011_mealy (
    input  wire clk, rst_n, en, din,
    output wire match,
    output reg  [1:0] state
);
    localparam M0=2'd0, M1=2'd1, M2=2'd2, M3=2'd3;
    reg [1:0] next_st;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) state <= M0;
        else if (en) state <= next_st;
    end
    always @(*) begin
        case (state)
            M0: next_st = din ? M1 : M0;
            M1: next_st = din ? M1 : M2;
            M2: next_st = din ? M3 : M0;
            M3: next_st = din ? M1 : M2; // overlap on din=1 -> M1
            default: next_st = M0;
        endcase
    end
    assign match = (state == M3) && din;
endmodule
