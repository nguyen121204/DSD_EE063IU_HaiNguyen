`timescale 1ns/1ps
module tb_lab2_ex1;
    reg  [3:0] hex;
    wire [6:0] seg;
    reg  [6:0] ref7 [0:15];
    integer i, err;

    hex7seg uut (.hex(hex), .seg(seg));

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_lab2_ex1);
        ref7[0]=7'b1000000; ref7[1]=7'b1111001; ref7[2]=7'b0100100; ref7[3]=7'b0110000;
        ref7[4]=7'b0011001; ref7[5]=7'b0010010; ref7[6]=7'b0000010; ref7[7]=7'b1111000;
        ref7[8]=7'b0000000; ref7[9]=7'b0010000; ref7[10]=7'b0001000; ref7[11]=7'b0000011;
        ref7[12]=7'b1000110; ref7[13]=7'b0100001; ref7[14]=7'b0000110; ref7[15]=7'b0001110;
        err = 0;
        $display("=== Lab 2 Exp 1: Hex-to-7Seg Decoder (EEEEIU22093) ===");
        for (i = 0; i < 16; i = i + 1) begin
            hex = i[3:0];
            #10;
            $display("hex=%h -> seg=%b (exp=%b)", hex, seg, ref7[i]);
            if (seg !== ref7[i]) err = err + 1;
        end
        #10;
        if (err == 0) $display("ALL TESTS PASSED: ERRORS = 0");
        else          $display("TESTS FAILED: ERRORS = %0d", err);
        $finish;
    end
endmodule
