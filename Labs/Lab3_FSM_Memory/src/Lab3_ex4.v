// ============================================================================
//  DSD Lab 3 - Experiment 4 : ROM - Scrolling message on the 8 HEX displays
//  Message: "HELLO DSD LAB3 - 22093"
// ============================================================================

module tick_gen #(parameter integer N = 50000000)
  (input clk, input rst_n, output reg tick);
  reg [31:0] cnt;
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      cnt  <= 32'd0;
      tick <= 1'b0;
    end else begin
      if (cnt >= N - 1) begin
        cnt  <= 32'd0;
        tick <= 1'b1;
      end else begin
        cnt  <= cnt + 1'b1;
        tick <= 1'b0;
      end
    end
  end
endmodule

// ---------------------------------------------------------------------------
// msg_rom : 32 x 7 ROM with SYNCHRONOUS read
// ---------------------------------------------------------------------------
module msg_rom (input clk, input [4:0] addr, output reg [6:0] q);
  localparam BL   = 7'b1111111, DASH = 7'b0111111,
             cH   = 7'b0001001, cE   = 7'b0000110, cL   = 7'b1000111, cO = 7'b1000000,
             cd   = 7'b0100001, cS   = 7'b0010010, cA   = 7'b0001000, cb = 7'b0000011,
             c3   = 7'b0110000, cP   = 7'b0001100,
             c2   = 7'b0100100, c0   = 7'b1000000, c9   = 7'b0010000;

  always @(posedge clk) begin
    case (addr)
      5'd00: q <= cH;   // H
      5'd01: q <= cE;   // E
      5'd02: q <= cL;   // L
      5'd03: q <= cL;   // L
      5'd04: q <= cO;   // O
      5'd05: q <= BL;   // (space)
      5'd06: q <= cd;   // d
      5'd07: q <= cS;   // S
      5'd08: q <= cd;   // d
      5'd09: q <= BL;   // (space)
      5'd10: q <= cL;   // L
      5'd11: q <= cA;   // A
      5'd12: q <= cb;   // b
      5'd13: q <= c3;   // 3
      5'd14: q <= BL;   // (space)
      5'd15: q <= DASH; // -
      5'd16: q <= BL;   // (space)
      5'd17: q <= c2;   // 2
      5'd18: q <= c2;   // 2
      5'd19: q <= c0;   // 0
      5'd20: q <= c9;   // 9
      5'd21: q <= c3;   // 3
      5'd22: q <= BL;   // (space)
      5'd23: q <= BL;
      5'd24: q <= BL;
      5'd25: q <= BL;
      5'd26: q <= BL;
      5'd27: q <= BL;
      default: q <= BL;
    endcase
  end
endmodule

// ---------------------------------------------------------------------------
// scroller : address counter + 8-character shift register
// ---------------------------------------------------------------------------
module scroller #(parameter [4:0] LEN = 5'd28)
  (input clk, input rst_n, input step, output [55:0] disp, output [4:0] addr_o);
  reg  [4:0]  addr;
  reg  [55:0] sh;
  wire [6:0]  ch;

  msg_rom rom (.clk(clk), .addr(addr), .q(ch));

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      addr <= 5'd0;
      sh   <= {8{7'b1111111}}; // all blank
    end else if (step) begin
      sh <= {sh[48:0], ch};    // shift left by 1 digit (7 bits), insert new char at HEX0
      if (addr == LEN - 1)
        addr <= 5'd0;
      else
        addr <= addr + 1'b1;
    end
  end

  assign disp   = sh;
  assign addr_o = addr;
endmodule

// ---------------------------------------------------------------------------
// Top level
//   SW[1:0] speed (1, 2, 4, 8 char/s)   SW[2] = pause   KEY[3] = reset
//   HEX7..HEX0 = scrolling text        LEDR[4:0] = ROM address
// ---------------------------------------------------------------------------
module lab3_ex4 #(parameter integer CLK_HZ = 50000000)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);

  wire clk = CLOCK_50, rst_n = KEY[3];
  wire t1, t2, t4, t8, tick;
  wire [55:0] d;
  wire [4:0]  a;

  tick_gen #(.N(50000000)) g1 (.clk(clk), .rst_n(rst_n), .tick(t1)); // 1 char/s
  tick_gen #(.N(25000000)) g2 (.clk(clk), .rst_n(rst_n), .tick(t2)); // 2 char/s
  tick_gen #(.N(12500000)) g4 (.clk(clk), .rst_n(rst_n), .tick(t4)); // 4 char/s
  tick_gen #(.N(6250000))  g8 (.clk(clk), .rst_n(rst_n), .tick(t8)); // 8 char/s

  assign tick = (SW[1:0] == 2'd0) ? t1 : (SW[1:0] == 2'd1) ? t2 :
                (SW[1:0] == 2'd2) ? t4 : t8;

  scroller #(.LEN(5'd28)) u_sc (.clk(clk), .rst_n(rst_n), .step(tick & ~SW[2]),
                               .disp(d), .addr_o(a));

  assign LEDR = {13'b0, a};
  assign LEDG = {8'b0, ~SW[2]};

  assign HEX0 = d[6:0];
  assign HEX1 = d[13:7];
  assign HEX2 = d[20:14];
  assign HEX3 = d[27:21];
  assign HEX4 = d[34:28];
  assign HEX5 = d[41:35];
  assign HEX6 = d[48:42];
  assign HEX7 = d[55:49];
endmodule
