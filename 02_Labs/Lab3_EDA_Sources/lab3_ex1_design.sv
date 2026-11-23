// DSD Lab 3 - Experiment 1: 2-Stage Synchronizer & Falling-Edge Detector
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module key_pulse (
    input  wire clk, rst_n, key_n,
    output wire pulse, pressed
);
    reg s1, s2, s3;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            s1 <= 1'b1; s2 <= 1'b1; s3 <= 1'b1;
        end else begin
            s1 <= key_n;
            s2 <= s1;
            s3 <= s2;
        end
    end
    assign pulse   = s3 & ~s2;
    assign pressed = ~s2;
endmodule
