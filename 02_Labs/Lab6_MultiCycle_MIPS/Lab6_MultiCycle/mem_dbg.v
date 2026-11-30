module mem_dbg #(parameter MEMFILE = "memfile.dat")
               (input         clk, we,
                input  [31:0] a,
                input  [31:0] wd,
                output [31:0] rd,
                input  [5:0]  a2,
                output [31:0] rd2);
  reg [31:0] RAM [0:63];
  initial $readmemh(MEMFILE, RAM);
  assign rd  = RAM[a[7:2]];
  assign rd2 = RAM[a2];
  always @(posedge clk)
    if (we) RAM[a[7:2]] <= wd;
endmodule
