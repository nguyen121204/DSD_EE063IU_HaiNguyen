`timescale 1ns/1ps
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module tb;
  reg  [3:0] n;
  wire p_str, p_df, p_beh;
  integer i, d, errors = 0;
  reg exp_p;

  prime4_str u1 (n, p_str);
  prime4_df  u2 (n, p_df);
  prime4_beh u3 (n, p_beh);

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("DSD_HW4_EEEEIU22093_P1_V | Nguyen Hong Hai Nguyen (EEEEIU22093)");
    $display(" dec  bin  | exp | str df beh | status");
    for (i = 0; i < 16; i = i + 1) begin
      n = i[3:0];
      #10;
      if (i < 2) begin
        exp_p = 1'b0;
      end else begin
        exp_p = 1'b1;
        for (d = 2; d < i; d = d + 1) begin
          if ((i % d) == 0) exp_p = 1'b0;
        end
      end

      if (p_str === exp_p && p_df === exp_p && p_beh === exp_p)
        $display(" %2d  %b |  %b  |  %b  %b   %b  | PASS", i, n, exp_p, p_str, p_df, p_beh);
      else begin
        $display(" %2d  %b |  %b  |  %b  %b   %b  | FAIL", i, n, exp_p, p_str, p_df, p_beh);
        errors = errors + 1;
      end
    end
    $display("checked 16 input combinations");
    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
