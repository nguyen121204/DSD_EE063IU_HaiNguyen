module pwm4 (input clk, rst, input [3:0] duty, output reg pwm);
  reg [3:0] cnt;
  always @(posedge clk or posedge rst)
    if (rst) begin cnt <= 0; pwm <= 0; end
    else begin
      pwm <= (cnt < duty);
      cnt <= cnt + 1;
    end
endmodule
