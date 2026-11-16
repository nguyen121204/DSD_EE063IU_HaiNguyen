`timescale 1ns/1ps
// Student: Nguyen Hong Hai Nguyen | ID: EEEEIU22093
module tb;
  reg  [3:0] a, b;
  reg        cin;
  wire [3:0] s_str, s_df, s_beh;
  wire       co_str, co_df, co_beh;
  integer ia, ib, ic, total, errors = 0;
  reg  [3:0] exp_s;
  reg        exp_co;

  bcdadd_str u1 (a, b, cin, s_str, co_str);
  bcdadd_df  u2 (a, b, cin, s_df,  co_df);
  bcdadd_beh u3 (a, b, cin, s_beh, co_beh);

  initial begin
    $dumpfile("dump.vcd"); $dumpvars(0, tb);
    $display("DSD_HW4_EEEEIU22093_P4_V | Nguyen Hong Hai Nguyen (EEEEIU22093)");
    $display(" a  b cin | exp(c s) | str(c s) df(c s) beh(c s) | status");
    for (ia = 0; ia < 10; ia = ia + 1) begin
      for (ib = 0; ib < 10; ib = ib + 1) begin
        for (ic = 0; ic < 2; ic = ic + 1) begin
          a = ia[3:0]; b = ib[3:0]; cin = ic[0];
          #10;
          total  = ia + ib + ic;
          exp_co = (total / 10) ? 1'b1 : 1'b0;
          exp_s  = total % 10;
          if (co_str === exp_co && s_str === exp_s &&
              co_df  === exp_co && s_df  === exp_s &&
              co_beh === exp_co && s_beh === exp_s) begin
            if (ia == ib)
              $display(" %0d  %0d  %0d  |   %0d %0d   |   %0d %0d     %0d %0d     %0d %0d    | PASS",
                       ia, ib, ic, exp_co, exp_s, co_str, s_str, co_df, s_df, co_beh, s_beh);
          end else begin
            $display(" %0d  %0d  %0d  |   %0d %0d   |   %0d %0d     %0d %0d     %0d %0d    | FAIL",
                     ia, ib, ic, exp_co, exp_s, co_str, s_str, co_df, s_df, co_beh, s_beh);
            errors = errors + 1;
          end
        end
      end
    end
    $display("checked 200 valid BCD input combinations");
    $display("Errors = %0d", errors);
    $finish;
  end
endmodule
