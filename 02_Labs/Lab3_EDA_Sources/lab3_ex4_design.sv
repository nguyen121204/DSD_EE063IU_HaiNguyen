// DSD Lab 3 - Experiment 4: Synchronous ROM & 8-Char Scrolling Display
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module msg_rom (
    input  wire       clk,
    input  wire [4:0] addr,
    output reg  [6:0] q
);
    localparam BL=7'b1111111, DASH=7'b0111111,
               cH=7'b0001001, cE=7'b0000110, cL=7'b1000111, cO=7'b1000000,
               cd=7'b0100001, cS=7'b0010010, cA=7'b0001000, cb=7'b0000011,
               c3=7'b0110000, c2=7'b0100100, c0=7'b1000000, c9=7'b0010000;
    always @(posedge clk) begin
        case (addr)
            5'd00: q <= cH;   5'd01: q <= cE;   5'd02: q <= cL;   5'd03: q <= cL;
            5'd04: q <= cO;   5'd05: q <= BL;   5'd06: q <= cd;   5'd07: q <= cS;
            5'd08: q <= cd;   5'd09: q <= BL;   5'd10: q <= cL;   5'd11: q <= cA;
            5'd12: q <= cb;   5'd13: q <= c3;   5'd14: q <= DASH; 5'd15: q <= c2;
            5'd16: q <= c2;   5'd17: q <= c0;   5'd18: q <= c9;   5'd19: q <= c3;
            default: q <= BL;
        endcase
    end
endmodule

module scroller #(parameter [4:0] LEN = 5'd24) (
    input  wire        clk, rst_n, step,
    output wire [55:0] disp,
    output wire [4:0]  addr_o
);
    reg  [4:0]  addr;
    reg  [55:0] sh;
    wire [6:0]  ch;
    msg_rom rom (.clk(clk), .addr(addr), .q(ch));
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            addr <= 5'd0;
            sh   <= {8{7'b1111111}};
        end else if (step) begin
            sh   <= {sh[48:0], ch};
            addr <= (addr == LEN - 1) ? 5'd0 : (addr + 1'b1);
        end
    end
    assign disp   = sh;
    assign addr_o = addr;
endmodule
