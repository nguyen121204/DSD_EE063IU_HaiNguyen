module and_gate_tb;

reg ta,tb;
wire ty;
and_gate_s  DUT(ta,tb,ty);
initial begin
$monitor($time, ,"a=%b,b=%b,y=%b",ta,tb,ty);
$dumpfile("and_gate_tb.vcd");
$dumpvars(0,and_gate_tb);
        ta=0; tb=0;
    #5  ta=0; tb=1;
    #5  ta=1; tb=0;    
    #5  ta=1; tb=1;
    #5  $finish;
end
                
endmodule

module and_gate_s(a,b,y);
input a,b;
output y;

and(y,a,b);
                
endmodule