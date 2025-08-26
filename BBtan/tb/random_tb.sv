`timescale 1ns/10ps
`define CYCLE   10
`define HCYCLE  5

module random_tb;
    reg [3:0]  types [0:6][0:8];
	reg [10:0] blood [0:6][0:8];
    reg i_clk, i_rst, i_start;
    reg [4:0] layer;
    reg finish
    
    move move(
        .i_clk(i_clk),
        .i_rst(i_rst),
        .i_start(i_start),
        .layer(layer),
        .new_type(types),
        .new_blood(blood),
        .finish(finish)
    );

   initial begin
       $fsdbDumpfile("random.fsdb");
       $fsdbDumpvars;
   end

    initial begin
        clk = 1;
        i_rst = 1'b1;
        layer = 5'd5;
        i_start = 0;
        #(`CYCLE*0.5) i_rst = 1'b0;
        #(`CYCLE*2.0) i_rst = 1'b1;
        #(`CYCLE*38);
        i_start = 1;
        #(`CYCLE*100000000);
        #(`CYCLE) $finish;
    end

    always #(`CYCLE*0.5) clk = ~clk;

endmodule    

