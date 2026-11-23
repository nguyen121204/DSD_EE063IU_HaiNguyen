/* 
 * Do not change Module name 
*/
module testmux;
   reg t_A,t_B,t_select;
   wire t_OUT;
   mux2x1_df DUT(t_A,t_B,t_select,t_OUT);
   initial
   begin
   $monitor ($time,,"t_A=%b,t_B=%b,t_select=%b,t_OUT=%b" ,t_A,t_B,t_select,t_OUT);
    $dumpfile("testmux.vcd");
    $dumpvars(0,testmux);
   t_A=0;t_B=0;
   t_select=0;
   #5 t_B=1;
   #5 t_select=1;
   #5 t_A=1;
   #5 $finish;
   end
endmodule



module mux2x1_df (A,B,select,OUT);
   input A,B,select;
   output OUT;
   assign OUT = select ? A : B;
endmodule 