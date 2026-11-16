// Example 56: Dual-Port RAM with Enable on Each Port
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
module dpram_en_gate (input clk, input ena, input enb, input wea,
                      input [4:0] addra, input [4:0] addrb, input [3:0] dia,
                      output [3:0] doa, output [3:0] dob);
  wire       wen;
  wire [4:0] read_addra, read_addrb;
  and g_we (wen, ena, wea);
  reg_en_gate #(5) ra (.clk(clk), .en(ena), .d(addra), .q(read_addra));
  reg_en_gate #(5) rb (.clk(clk), .en(enb), .d(addrb), .q(read_addrb));
  ram32x4_gate array (.clk(clk), .we(wen), .wa(addra), .di(dia),
                      .ra0(read_addra), .rd0(doa), .ra1(read_addrb), .rd1(dob));
endmodule

// ---------------- (2) Data-flow model ----------------
module dpram_en_dataflow (input clk, input ena, input enb, input wea,
                          input [4:0] addra, input [4:0] addrb, input [3:0] dia,
                          output [3:0] doa, output [3:0] dob);
  // storage: 32 words x 4 bits as one 128-bit vector, word w = mem[4*w +: 4]
  wire [127:0] mem, mem_m, mem_n;
  genvar w;
  generate for (w = 0; w < 32; w = w + 1) begin : word
    assign mem_n[4*w +: 4] = (ena & wea && (addra == w)) ? dia : mem[4*w +: 4];
  end endgenerate
  assign mem_m = ~clk ? mem_n : mem_m;          // master latches
  assign mem   =  clk ? mem_m : mem;            // slave latches
  wire [4:0] read_addra, read_addrb, am, bm;
  assign am = ~clk ? (ena ? addra : read_addra) : am;
  assign read_addra =  clk ? am : read_addra;
  assign bm = ~clk ? (enb ? addrb : read_addrb) : bm;
  assign read_addrb =  clk ? bm : read_addrb;
  assign doa = mem[4*read_addra +: 4];
  assign dob = mem[4*read_addrb +: 4];
endmodule

// ---------------- (3) Behavioral model (template, corrected) ----------------
module dpram_en_behav (input clk, input ena, input enb, input wea,
                       input [4:0] addra, input [4:0] addrb, input [3:0] dia,
                       output [3:0] doa, output [3:0] dob);
  reg [3:0] ram [31:0];
  reg [4:0] read_addra, read_addrb;
  always @(posedge clk)
  begin
    if (ena) begin
      if (wea) begin
        ram[addra] <= dia;
      end
      read_addra <= addra;            // FIX: missing in the course template
    end
  end

  always @(posedge clk)
  begin
    if (enb) begin
      read_addrb <= addrb;
    end
  end
  assign doa = ram[read_addra];
  assign dob = ram[read_addrb];
endmodule
