`timescale 1ns/1ps
// ============================================================================
// Problem 2: 4-Bit Binary Adder / Subtractor with Overflow Detection
// Three Models: addsub_str, addsub_df, addsub_beh
// Student Name: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
// ============================================================================

// 1-Bit Full Adder leaf module using gate primitives
module full_adder(
    input  wire a,
    input  wire b,
    input  wire cin,
    output wire sum,
    output wire cout
);
    wire w1, w2, w3;
    xor g_s1(w1, a, b);
    xor g_s2(sum, w1, cin);
    and g_c1(w2, a, b);
    and g_c2(w3, w1, cin);
    or  g_c3(cout, w2, w3);
endmodule

// Model 1: Structural Model (4 full adders + XOR primitives, NO assign)
module addsub_str(
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       m,
    output wire [3:0] s,
    output wire       cout,
    output wire       ovf
);
    wire [3:0] b_xor;
    wire c1, c2, c3, c4;

    // XOR gates invert b when m = 1 (two's complement negation)
    xor g_x0(b_xor[0], b[0], m);
    xor g_x1(b_xor[1], b[1], m);
    xor g_x2(b_xor[2], b[2], m);
    xor g_x3(b_xor[3], b[3], m);

    // Ripple-carry chain of 4 Full Adders with cin = m
    full_adder fa0 (.a(a[0]), .b(b_xor[0]), .cin(m),  .sum(s[0]), .cout(c1));
    full_adder fa1 (.a(a[1]), .b(b_xor[1]), .cin(c1), .sum(s[1]), .cout(c2));
    full_adder fa2 (.a(a[2]), .b(b_xor[2]), .cin(c2), .sum(s[2]), .cout(c3));
    full_adder fa3 (.a(a[3]), .b(b_xor[3]), .cin(c3), .sum(s[3]), .cout(c4));

    buf g_cout(cout, c4);
    xor g_ovf(ovf, c4, c3); // Signed overflow: c4 XOR c3
endmodule

// Model 2: Dataflow Model with continuous assignments
module addsub_df(
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       m,
    output wire [3:0] s,
    output wire       cout,
    output wire       ovf
);
    wire [4:0] sum_ext;
    wire [3:0] c3_calc;
    wire c3;

    assign sum_ext = a + (b ^ {4{m}}) + m;
    assign s = sum_ext[3:0];
    assign cout = sum_ext[4];

    // Compute internal carry c3 to determine overflow
    assign c3_calc = a[2:0] + (b[2:0] ^ {3{m}}) + m;
    assign c3 = c3_calc[3];
    assign ovf = cout ^ c3;
endmodule

// Model 3: Behavioral Model using procedural always @(*)
module addsub_beh(
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       m,
    output reg  [3:0] s,
    output reg        cout,
    output reg        ovf
);
    reg [4:0] res;
    reg c3;

    always @(*) begin
        if (m) begin
            res = a + (~b) + 1'b1;
            s = res[3:0];
            cout = res[4];
            c3 = (a[2:0] + (~b[2:0]) + 1'b1) >> 3;
            ovf = cout ^ c3;
        end else begin
            res = a + b;
            s = res[3:0];
            cout = res[4];
            c3 = (a[2:0] + b[2:0]) >> 3;
            ovf = cout ^ c3;
        end
    end
endmodule
