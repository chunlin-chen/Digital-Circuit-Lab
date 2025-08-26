`timescale 1ns/10ps
`define CYCLE   10
`define HCYCLE  5

module sin_tb;
    reg clk;
   
    reg [7:0] i_angle;
    reg [6:0] Cos;
    reg [6:0] Sin;
    
    sin_cos sincos(
        .clock(clk),
        .i_angle(i_angle),
        .Cos(Cos),
        .Sin(Sin)
    );

   initial begin
       $fsdbDumpfile("sin_cos.fsdb");
       $fsdbDumpvars;
   end

    initial begin
        clk = 1;
        rst_n = 1'b1;
        i_angle = 8'd30;
        #(`CYCLE*0.5) rst_n = 1'b0;
        #(`CYCLE*2.0) rst_n = 1'b1;    
        #(`CYCLE*10);
        i_angle = 8'd45;
        #(`CYCLE*10);
        i_angle = 8'd90;
        #(`CYCLE*10);
        i_angle = 8'd120;
        #(`CYCLE*10);
        i_angle = 8'd135;
        #(`CYCLE*10);
        i_angle = 8'd180;
        #(`CYCLE*10);        
        #(`CYCLE) $finish;
    end

    always #(`CYCLE*0.5) clk = ~clk;

endmodule    

