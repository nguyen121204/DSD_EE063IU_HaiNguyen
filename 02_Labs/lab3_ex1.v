// ============================================================================
// File: lab3_ex1.v
// Module: lab3_ex1
// Description: Lab 3 Experiment 1 - Input Conditioning & Edge Detection
// Display Layout on DE2-115:
//   - Left 4 displays  (HEX7-HEX4): Fixed Student ID "2093"
//   - Middle displays  (HEX3-HEX2): Blanked off (OFF)
//   - Right 2 displays (HEX1-HEX0): Key press count (00 to FF)
// Target Board: Altera DE2-115 (EP4CE115F29C7)
// ============================================================================

// ---------------------------------------------------------------------------
// Module: key_pulse
// Function: 2-stage synchronizer + 1 history flip-flop
//           Generates a 1-clock pulse on falling edge of active-low KEY
// ---------------------------------------------------------------------------
module key_pulse (
    input  wire clk,
    input  wire rst_n,
    input  wire key_n,
    output wire pulse,
    output wire pressed
);
    reg s1, s2, s3;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            s1 <= 1'b1;
            s2 <= 1'b1;
            s3 <= 1'b1;
        end else begin
            s1 <= key_n;
            s2 <= s1;
            s3 <= s2;
        end
    end

    // Active-low key: 1 = released, 0 = pressed
    assign pulse   = s3 & ~s2;
    assign pressed = ~s2;

endmodule

// ---------------------------------------------------------------------------
// Module: hex7seg
// Function: 4-bit hex digit to 7-segment decoder (Active-Low: 0 = ON)
// ---------------------------------------------------------------------------
module hex7seg (
    input  wire [3:0] hex,
    output reg  [6:0] seg
);
    always @(*) begin
        case (hex)
            4'h0: seg = 7'b1000000;
            4'h1: seg = 7'b1111001;
            4'h2: seg = 7'b0100100;
            4'h3: seg = 7'b0110000;
            4'h4: seg = 7'b0011001;
            4'h5: seg = 7'b0010010;
            4'h6: seg = 7'b0000010;
            4'h7: seg = 7'b1111000;
            4'h8: seg = 7'b0000000;
            4'h9: seg = 7'b0010000;
            4'hA: seg = 7'b0001000;
            4'hB: seg = 7'b0000011;
            4'hC: seg = 7'b1000110;
            4'hD: seg = 7'b0100001;
            4'hE: seg = 7'b0000110;
            4'hF: seg = 7'b0001110;
            default: seg = 7'b1111111;
        endcase
    end
endmodule

// ---------------------------------------------------------------------------
// Top-Level Module: lab3_ex1
// Key Mappings:
//   KEY[1]: Count input (increments presses count on HEX1-HEX0)
//   KEY[0]: Clear counter (resets presses to 00)
//   KEY[3]: Asynchronous active-low reset
// ---------------------------------------------------------------------------
module lab3_ex1 (
    input  wire        CLOCK_50,
    input  wire [3:0]  KEY,
    input  wire [17:0] SW,
    output wire [17:0] LEDR,
    output wire [8:0]  LEDG,
    output wire [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7
);
    wire clk   = CLOCK_50;
    wire rst_n = KEY[3];
    wire p_count, p_clear, held, unused;

    reg  [7:0]  presses;
    reg  [31:0] level_cnt;

    // Synchronizer & edge detector for KEY[1] (count) and KEY[0] (clear)
    key_pulse kp1 (
        .clk    (clk),
        .rst_n  (rst_n),
        .key_n  (KEY[1]),
        .pulse  (p_count),
        .pressed(held)
    );

    key_pulse kp0 (
        .clk    (clk),
        .rst_n  (rst_n),
        .key_n  (KEY[0]),
        .pulse  (p_clear),
        .pressed(unused)
    );

    // Counter logic
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            presses   <= 8'd0;
            level_cnt <= 32'd0;
        end else if (p_clear) begin
            presses   <= 8'd0;
            level_cnt <= 32'd0;
        end else begin
            if (p_count) begin
                presses <= presses + 1'b1;
            end
            if (held) begin
                level_cnt <= level_cnt + 1'b1;
            end
        end
    end

    // LED indicators
    assign LEDR = 18'b0;
    assign LEDG = {7'b0, held, p_count};

    // -----------------------------------------------------------------------
    // Left 4 Displays (HEX7 - HEX4): Fixed Student ID "2093"
    // -----------------------------------------------------------------------
    hex7seg h7 (.hex(4'd2), .seg(HEX7)); // Display '2'
    hex7seg h6 (.hex(4'd0), .seg(HEX6)); // Display '0'
    hex7seg h5 (.hex(4'd9), .seg(HEX5)); // Display '9'
    hex7seg h4 (.hex(4'd3), .seg(HEX4)); // Display '3'

    // -----------------------------------------------------------------------
    // Middle Displays (HEX3 - HEX2): Blanked off
    // -----------------------------------------------------------------------
    assign HEX3 = 7'h7F;
    assign HEX2 = 7'h7F;

    // -----------------------------------------------------------------------
    // Right 2 Displays (HEX1 - HEX0): Key press count (00 to FF)
    // -----------------------------------------------------------------------
    hex7seg h1 (.hex(presses[7:4]), .seg(HEX1)); // Tens digit
    hex7seg h0 (.hex(presses[3:0]), .seg(HEX0)); // Units digit

endmodule
