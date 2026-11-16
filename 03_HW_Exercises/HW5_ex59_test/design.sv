// Example 59: FSM with a Single Process (registered output)
// design.sv = dsd_cells.v (gate-level cell library) + gate-level, data-flow and behavioral models

// ============================================================================
//  dsd_cells.v  --  Gate-level (structural) standard-cell library for DSD
//  Every cell is built ONLY from Verilog gate primitives (nand, nor, and, or,
//  not, xor, bufif0). Small #1 delays on storage loops make feedback settle
//  cleanly in an event-driven simulator (QuestaSim / Icarus).
// ============================================================================
`timescale 1ns/1ps

// ---------------------------------------------------------------------------
// D flip-flop, positive edge, active-HIGH asynchronous set / reset
// (classic 74LS74 six-NAND edge-triggered structure)
// ---------------------------------------------------------------------------
module dff_sr_gate (input clk, input d, input set, input rst,
                    output q, output qn);
  wire pre_n, clr_n, n1, n2, n3, n4;
  not #1 (pre_n, set);
  not #1 (clr_n, rst);
  nand #1 g1 (n1, pre_n, n4, n2);
  nand #1 g2 (n2, n1, clr_n, clk);
  nand #1 g3 (n3, n2, clk, n4);
  nand #1 g4 (n4, n3, clr_n, d);
  nand #1 g5 (q,  pre_n, n2, qn);
  nand #1 g6 (qn, q, n3, clr_n);
endmodule

// D flip-flop, positive edge, no asynchronous inputs
module dff_gate (input clk, input d, output q);
  wire qn;
  dff_sr_gate u (.clk(clk), .d(d), .set(1'b0), .rst(1'b0), .q(q), .qn(qn));
endmodule

// D flip-flop, positive edge, asynchronous reset (active high)
module dff_r_gate (input clk, input d, input rst, output q);
  wire qn;
  dff_sr_gate u (.clk(clk), .d(d), .set(1'b0), .rst(rst), .q(q), .qn(qn));
endmodule

// D flip-flop, positive edge, asynchronous set (active high)
module dff_s_gate (input clk, input d, input set, output q);
  wire qn;
  dff_sr_gate u (.clk(clk), .d(d), .set(set), .rst(1'b0), .q(q), .qn(qn));
endmodule

// D flip-flop, NEGATIVE edge (inverter on the clock input)
module dff_n_gate (input clk, input d, output q);
  wire clk_n, qn;
  not #1 (clk_n, clk);
  dff_sr_gate u (.clk(clk_n), .d(d), .set(1'b0), .rst(1'b0), .q(q), .qn(qn));
endmodule

// ---------------------------------------------------------------------------
// Gated D latch (level sensitive, transparent while g = 1),
// active-HIGH asynchronous set / reset.  4-NAND core + forcing inputs.
// ---------------------------------------------------------------------------
module dlatch_sr_gate (input g, input d, input set, input rst,
                       output q, output qn);
  wire dn, s_n, r_n, pre_n, clr_n;
  not  #1 (dn, d);
  not  #1 (pre_n, set);
  not  #1 (clr_n, rst);
  nand #1 (s_n, d,  g, clr_n);       // set request (blocked by clear)
  nand #1 (r_n, dn, g, pre_n);       // reset request (blocked by preset)
  nand #1 (q,  s_n, qn, pre_n);
  nand #1 (qn, r_n, q,  clr_n);
endmodule

// ---------------------------------------------------------------------------
// Combinational building blocks
// ---------------------------------------------------------------------------
module mux2_gate (input a, input b, input s, output y);   // y = s ? b : a
  wire sn, t0, t1;
  not (sn, s);
  and (t0, a, sn);
  and (t1, b, s);
  or  (y, t0, t1);
endmodule

module ha_gate (input a, input b, output s, output c);    // half adder
  xor (s, a, b);
  and (c, a, b);
endmodule

module fa_gate (input a, input b, input ci, output s, output co); // full adder
  wire p, g, t;
  xor (p, a, b);
  xor (s, p, ci);
  and (g, a, b);
  and (t, p, ci);
  or  (co, g, t);
endmodule

// ============================================================================
//  Hierarchical (structural) blocks built only from the cells above
// ============================================================================

// N-bit 2:1 multiplexer bus   y = s ? b : a
module mux2_bus_gate #(parameter N = 8) (input [N-1:0] a, input [N-1:0] b,
                                         input s, output [N-1:0] y);
  genvar i;
  generate for (i = 0; i < N; i = i + 1) begin : bit_
    mux2_gate m (.a(a[i]), .b(b[i]), .s(s), .y(y[i]));
  end endgenerate
endmodule

// N-bit register (positive edge D flip-flops)
module reg_gate #(parameter N = 8) (input clk, input [N-1:0] d, output [N-1:0] q);
  genvar i;
  generate for (i = 0; i < N; i = i + 1) begin : bit_
    dff_gate ff (.clk(clk), .d(d[i]), .q(q[i]));
  end endgenerate
endmodule

// N-bit register with load enable (mux feedback):  if (en) q <= d
module reg_en_gate #(parameter N = 8) (input clk, input en, input [N-1:0] d,
                                       output [N-1:0] q);
  wire [N-1:0] dn;
  mux2_bus_gate #(N) m (.a(q), .b(d), .s(en), .y(dn));
  reg_gate      #(N) r (.clk(clk), .d(dn), .q(q));
endmodule

// N-bit ripple-carry adder   {co,s} = a + b + ci
module add_rca_gate #(parameter N = 8) (input [N-1:0] a, input [N-1:0] b,
                                        input ci, output [N-1:0] s, output co);
  wire [N:0] c;
  buf (c[0], ci);
  genvar i;
  generate for (i = 0; i < N; i = i + 1) begin : fa_
    fa_gate f (.a(a[i]), .b(b[i]), .ci(c[i]), .s(s[i]), .co(c[i+1]));
  end endgenerate
  buf (co, c[N]);
endmodule

// Unsigned N x M array multiplier  p = a * b  (AND partial products + RCA rows)
module mul_array_gate #(parameter N = 8, parameter M = 4)
  (input [N-1:0] a, input [M-1:0] b, output [N+M-1:0] p);
  wire [N*M-1:0]     pp;            // pp[j*N + i] = a[i] & b[j]
  wire [(N+1)*M-1:0] row;           // row j = {carry, sum[N-1:0]}
  genvar i, j;
  generate
    for (j = 0; j < M; j = j + 1) begin : pp_row
      for (i = 0; i < N; i = i + 1) begin : pp_bit
        and g (pp[j*N+i], a[i], b[j]);
      end
    end
    // row 0 is just the first partial product, carry 0
    for (i = 0; i < N; i = i + 1) begin : r0
      buf b0 (row[i], pp[i]);
    end
    buf bz (row[N], 1'b0);
    buf p0 (p[0], pp[0]);
    for (j = 1; j < M; j = j + 1) begin : add_row
      add_rca_gate #(N) add (.a(pp[j*N +: N]),
                             .b(row[(j-1)*(N+1)+1 +: N]),   // previous row >> 1
                             .ci(1'b0),
                             .s(row[j*(N+1) +: N]),
                             .co(row[j*(N+1)+N]));
      buf pj (p[j], row[j*(N+1)]);
    end
    for (i = 1; i <= N; i = i + 1) begin : top
      buf pt (p[M-1+i], row[(M-1)*(N+1)+i]);
    end
  endgenerate
endmodule

// 5-to-32 line decoder with enable (one AND gate per output line)
module dec5to32_gate (input [4:0] a, input en, output [31:0] y);
  wire [4:0] an;
  not n0 (an[0], a[0]); not n1 (an[1], a[1]); not n2 (an[2], a[2]);
  not n3 (an[3], a[3]); not n4 (an[4], a[4]);
  genvar w, k;
  generate for (w = 0; w < 32; w = w + 1) begin : line
    wire [4:0] lit;
    for (k = 0; k < 5; k = k + 1) begin : l
      if ((w >> k) & 1) begin : t buf b (lit[k], a[k]);  end
      else              begin : f buf b (lit[k], an[k]); end
    end
    and g (y[w], lit[0], lit[1], lit[2], lit[3], lit[4], en);
  end endgenerate
endmodule

// 32 x 4 RAM array: synchronous write port, two asynchronous read ports.
// Storage = 128 D flip-flops, each with a write-select mux; read = AND-OR mux.
module ram32x4_gate (input clk, input we, input [4:0] wa, input [3:0] di,
                     input [4:0] ra0, output [3:0] rd0,
                     input [4:0] ra1, output [3:0] rd1);
  wire [31:0]  wsel, rsel0, rsel1;
  wire [127:0] mem;                     // mem[4*w + b]
  dec5to32_gate dw (.a(wa),  .en(we),   .y(wsel));
  dec5to32_gate d0 (.a(ra0), .en(1'b1), .y(rsel0));
  dec5to32_gate d1 (.a(ra1), .en(1'b1), .y(rsel1));
  genvar w, b;
  generate
    for (w = 0; w < 32; w = w + 1) begin : word
      for (b = 0; b < 4; b = b + 1) begin : bitc
        wire dn;
        mux2_gate m  (.a(mem[4*w+b]), .b(di[b]), .s(wsel[w]), .y(dn));
        dff_gate  ff (.clk(clk), .d(dn), .q(mem[4*w+b]));
      end
    end
    for (b = 0; b < 4; b = b + 1) begin : rport
      wire [31:0] t0, t1, o0, o1;       // AND terms and OR chain
      for (w = 0; w < 32; w = w + 1) begin : term
        and a0 (t0[w], rsel0[w], mem[4*w+b]);
        and a1 (t1[w], rsel1[w], mem[4*w+b]);
        if (w == 0) begin : first
          buf c0 (o0[0], t0[0]);  buf c1 (o1[0], t1[0]);
        end else begin : chain
          or  c0 (o0[w], o0[w-1], t0[w]);  or c1 (o1[w], o1[w-1], t1[w]);
        end
      end
      buf ob0 (rd0[b], o0[31]);
      buf ob1 (rd1[b], o1[31]);
    end
  endgenerate
endmodule


// ---------------- (1) Gate-level / structural model ----------------
module fsm1_gate (input clk, input reset, input x1, output outp);
  wire [1:0] state;                       // q1 q0
  wire       x1n, idle, ta, tb, t;
  wire [1:0] ns;
  not  g0 (x1n, x1);
  nor  g1 (idle, state[1], state[0]);     // present state is s1 (00)
  and  g2 (ta, idle, x1n);                // s1 and x1 = 0 -> s3
  and  g3 (tb, idle, x1);                 // s1 and x1 = 1 -> s2
  xor  g4 (t, state[1], state[0]);        // s2 or s3 -> s4
  or   g5 (ns[1], ta, t);                 // q1+ = q1'q0'x1' + (q1 ^ q0)
  or   g6 (ns[0], tb, t);                 // q0+ = q1'q0'x1  + (q1 ^ q0)
  dff_r_gate f1 (.clk(clk), .d(ns[1]), .rst(reset), .q(state[1]));
  dff_r_gate f0 (.clk(clk), .d(ns[0]), .rst(reset), .q(state[0]));
  wire on;
  nand g7 (on, ns[1], ns[0]);             // outp+ = 0 only when next state = s4
  dff_s_gate fo (.clk(clk), .d(on), .set(reset), .q(outp));   // reset -> outp = 1
endmodule

// ---------------- (2) Data-flow model ----------------
module fsm1_dataflow (input clk, input reset, input x1, output outp);
  wire [1:0] state, ns, sm;
  assign ns[1] = (~state[1] & ~state[0] & ~x1) | (state[1] ^ state[0]);
  assign ns[0] = (~state[1] & ~state[0] &  x1) | (state[1] ^ state[0]);
  assign sm    = reset ? 2'b00 : (~clk ? ns : sm);      // state register
  assign state = reset ? 2'b00 : ( clk ? sm : state);   // (async reset)
  wire on, om;
  assign on   = ~(ns[1] & ns[0]);
  assign om   = reset ? 1'b1 : (~clk ? on : om);        // output register
  assign outp = reset ? 1'b1 : ( clk ? om : outp);      // (async set)
endmodule

// ---------------- (3) Behavioral model (template code) ----------------
module fsm1_behav (input clk, input reset, input x1, output reg outp);
  reg [1:0] state;
  parameter s1 = 2'b00; parameter s2 = 2'b01;
  parameter s3 = 2'b10; parameter s4 = 2'b11;
  always @(posedge clk or posedge reset)
  begin
    if (reset) begin
      state <= s1; outp <= 1'b1;
    end
    else begin
      case (state)
        s1: begin
              if (x1 == 1'b1) begin
                state <= s2;
                outp  <= 1'b1;
              end
              else begin
                state <= s3;
                outp  <= 1'b1;
              end
            end
        s2: begin
              state <= s4;
              outp  <= 1'b0;
            end
        s3: begin
              state <= s4;
              outp  <= 1'b0;
            end
        s4: begin
              state <= s1;
              outp  <= 1'b1;
            end
      endcase
    end
  end
endmodule
