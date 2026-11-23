`timescale 1ns/1ps
module tb_lab3_ex3;
    reg clk, rst_n, tick, ped;
    wire load, dec, last, req;
    wire [3:0] t, load_val;
    wire [2:0] ns, ew, state;
    integer cyc, err;

    tl_timer u_dp  (.clk(clk), .rst_n(rst_n), .load(load), .dec(dec), .load_val(load_val), .t(t), .last(last));
    tl_fsm #(.T_G(4'd6), .T_Y(4'd2), .T_R(4'd1), .T_SHORT(4'd2)) u_fsm (
        .clk(clk), .rst_n(rst_n), .tick(tick), .ped(ped), .last(last), .t(t),
        .load(load), .dec(dec), .load_val(load_val), .ns(ns), .ew(ew), .state(state), .req(req)
    );

    initial clk = 0;
    always #10 clk = ~clk;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_lab3_ex3);
        err = 0;
        rst_n = 0; tick = 0; ped = 0;
        $display("=== Lab 3 Exp 3: Traffic-Light Controller FSM+Datapath (EEEEIU22093) ===");
        #25; rst_n = 1;
        @(posedge clk); #2; // started <= 1, timer loaded with 6
        for (cyc = 0; cyc < 26; cyc = cyc + 1) begin
            @(negedge clk);
            tick = 1'b1;
            ped  = (cyc == 19) ? 1'b1 : 1'b0; // Pedestrian request during 2nd NS_G
            @(posedge clk); #2;
            // Safety invariant: never both non-red
            if ((ns != 3'b100) && (ew != 3'b100)) err = err + 1;
            $display("tick %2d | st=%0d | t=%0d | NS(RYG)=%b | EW(RYG)=%b | ped=%b req=%b",
                     cyc, state, t, ns, ew, ped, req);
            @(negedge clk);
            tick = 1'b0; ped = 1'b0;
            @(posedge clk);
        end
        #10;
        if (err == 0) $display("ALL TESTS PASSED: ERRORS = 0");
        else          $display("TESTS FAILED: ERRORS = %0d", err);
        $finish;
    end
endmodule
