// DSD Lab 3 - Experiment 5: Single-Port Synchronous RAM Pattern Recorder & Player
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module ram16x8 (
    input  wire       clk, we,
    input  wire [3:0] addr,
    input  wire [7:0] din,
    output reg  [7:0] dout
);
    reg [7:0] mem [0:15];
    always @(posedge clk) begin
        if (we) mem[addr] <= din;
        dout <= mem[addr];
    end
endmodule

module pattern_recorder (
    input  wire       clk, rst_n,
    input  wire       rec_en, play_en, store, tick,
    input  wire [7:0] sw_in,
    output wire [7:0] led_out,
    output reg  [3:0] length, addr,
    output reg  [1:0] mode
);
    localparam IDLE=2'd0, REC=2'd1, PLAY=2'd2;
    wire [7:0] ram_dout;
    wire we = (mode == REC) && store && (length < 4'd15);

    ram16x8 u_ram (.clk(clk), .we(we), .addr(addr), .din(sw_in), .dout(ram_dout));

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            mode <= IDLE; addr <= 4'd0; length <= 4'd0;
        end else begin
            case (mode)
                IDLE: begin
                    if (rec_en) begin mode <= REC; addr <= 4'd0; length <= 4'd0; end
                    else if (play_en && length > 0) begin mode <= PLAY; addr <= 4'd0; end
                end
                REC: begin
                    if (!rec_en) begin mode <= IDLE; addr <= 4'd0; end
                    else if (store && length < 4'd15) begin
                        addr   <= addr + 1'b1;
                        length <= length + 1'b1;
                    end
                end
                PLAY: begin
                    if (!play_en) begin mode <= IDLE; addr <= 4'd0; end
                    else if (tick) begin
                        addr <= (addr + 1'b1 >= length) ? 4'd0 : (addr + 1'b1);
                    end
                end
                default: mode <= IDLE;
            endcase
        end
    end
    assign led_out = (mode == PLAY) ? ram_dout : sw_in;
endmodule
