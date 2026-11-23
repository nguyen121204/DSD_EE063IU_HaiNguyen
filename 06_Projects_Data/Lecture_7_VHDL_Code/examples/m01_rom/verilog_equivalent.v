module rom8x4 (input [2:0] addr, output [3:0] data);
  reg [3:0] rom [0:7];
  initial begin
    rom[0] = 4'd0;  rom[1] = 4'd1;  rom[2] = 4'd1;
    rom[3] = 4'd2;  rom[4] = 4'd3;  rom[5] = 4'd5;
    rom[6] = 4'd8;  rom[7] = 4'd13;
  end
  assign data = rom[addr];
endmodule
