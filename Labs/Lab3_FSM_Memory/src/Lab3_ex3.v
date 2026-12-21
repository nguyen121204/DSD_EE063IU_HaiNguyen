
module hex7seg (input [3:0] hex, output reg [6:0] seg);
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

module key_pulse (input clk, input rst_n, input key_n, output pulse, output pressed);
  reg s1, s2, prev;
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      s1 <= 1'b0; s2 <= 1'b0; prev <= 1'b0;
    end else begin
      s1   <= ~key_n;
      s2   <= s1;
      prev <= s2;
    end
  end
  assign pressed = s2;
  assign pulse   = s2 & ~prev;
endmodule

module tick_gen #(parameter integer N = 50000000)
  (input clk, input rst_n, output reg tick);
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

module tl_timer (input clk, input rst_n, input load, input dec,
                 input [3:0] load_val, output reg [3:0] t, output last);
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n)    t <= 4'd1;
    else if (load) t <= load_val;
    else if (dec && t > 4'd0) t <= t - 1'b1;
  end
  assign last = (t == 4'd1);
endmodule

module tl_fsm #(parameter [3:0] T_G = 4'd6, T_Y = 4'd2, T_R = 4'd1, T_SHORT = 4'd2) (
  input clk, input rst_n, input tick, input ped, input last, input [3:0] t,
  output reg load, output reg dec, output reg [3:0] load_val,
  output reg [2:0] ns, output reg [2:0] ew, output [2:0] state, output reg req);
  localparam NS_G=3'd0, NS_Y=3'd1, ALL_R1=3'd2, EW_G=3'd3, EW_Y=3'd4, ALL_R2=3'd5;
  reg [2:0] st, nx;
  reg started;
  wire green = (st == NS_G) || (st == EW_G);

  function [3:0] dur;
    input [2:0] s;
    begin
      case (s)
        NS_G, EW_G: dur = T_G;
        NS_Y, EW_Y: dur = T_Y;
        default:    dur = T_R;
      endcase
    end
  endfunction

  always @(*) begin
    case (st)
      NS_G:   nx = NS_Y;
      NS_Y:   nx = ALL_R1;
      ALL_R1: nx = EW_G;
      EW_G:   nx = EW_Y;
      EW_Y:   nx = ALL_R2;
      default: nx = NS_G;
    endcase
  end

  always @(*) begin
    load = 1'b0; load_val = 4'd0; dec = 1'b0;
    if (!started) begin
      load = 1'b1; load_val = dur(st);
    end else if (tick) begin
      if (last) begin
        load = 1'b1; load_val = dur(nx);
      end else if (green && req && (t > T_SHORT)) begin
        load = 1'b1; load_val = T_SHORT;
      end else begin
        dec = 1'b1;
      end
    end
  end

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      st <= NS_G; started <= 1'b0; req <= 1'b0;
    end else begin
      if (!started) started <= 1'b1;
      if (ped) req <= 1'b1;
      if (started && tick && last) begin
        st <= nx;
        if (nx == NS_Y || nx == EW_Y) req <= 1'b0;
      end
    end
  end

  always @(*) begin
    case (st)
      NS_G:   begin ns = 3'b001; ew = 3'b100; end
      NS_Y:   begin ns = 3'b010; ew = 3'b100; end
      ALL_R1: begin ns = 3'b100; ew = 3'b100; end
      EW_G:   begin ns = 3'b100; ew = 3'b001; end
      EW_Y:   begin ns = 3'b100; ew = 3'b010; end
      default: begin ns = 3'b100; ew = 3'b100; end
    endcase
  end
  assign state = st;
endmodule

module lab3_ex3 #(parameter integer CLK_HZ = 50000000)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);
  wire clk = CLOCK_50, rst_n = KEY[3];
  wire t1, t10, tick, ped, held, load, dec, last, req;
  wire [3:0] t, load_val;
  wire [2:0] ns, ew, st;

  tick_gen #(.N(CLK_HZ))      g1  (.clk(clk), .rst_n(rst_n), .tick(t1));
  tick_gen #(.N(CLK_HZ / 10)) g10 (.clk(clk), .rst_n(rst_n), .tick(t10));
  assign tick = SW[17] ? t10 : t1;
  key_pulse kp (.clk(clk), .rst_n(rst_n), .key_n(KEY[1]), .pulse(ped), .pressed(held));

  tl_timer u_dp  (.clk(clk), .rst_n(rst_n), .load(load), .load_val(load_val), .dec(dec), .t(t), .last(last));
  tl_fsm   u_fsm (.clk(clk), .rst_n(rst_n), .tick(tick), .ped(ped), .t(t), .last(last),
                  .load(load), .load_val(load_val), .dec(dec), .ns(ns), .ew(ew), .state(st), .req(req));

  assign LEDR = {ns[2], ns[1], 14'b0, ew[2], ew[1]};
  assign LEDG = {1'b0, ns[0], 2'b0, req, 3'b0, ew[0]};
  hex7seg h0 (.hex(t),          .seg(HEX0));
  hex7seg h4 (.hex({1'b0, st}), .seg(HEX4));
  assign HEX1 = 7'h7F, HEX2 = 7'h7F, HEX3 = 7'h7F, HEX5 = 7'h7F, HEX6 = 7'h7F, HEX7 = 7'h7F;
endmodule
