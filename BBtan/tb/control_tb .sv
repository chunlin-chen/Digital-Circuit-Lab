`timescale 1ns/10ps
`define CYCLE   10
`define HCYCLE  5
`define CYCLE_FAST   6
`define HCYCLE_FAST  3

module move_tb;
    reg [3:0]  types [0:6][0:8];
	reg [10:0] blood [0:6][0:8];
    reg [19:0] starting;
    reg i_clk, i_clk_fast, i_rst, start, restart, shoot, dead;
	reg [7:0] angle;
    reg [19:0] ball_x [0:29];
    reg [19:0] ball_y [0:29];
    
    controll controll(
        .i_clk(i_clk),
        .i_clk_fast(i_clk_fast),
        .i_rst(i_rst),
        .start(start),
        .restart(restart),
        .shoot(shoot),
        .angle(angle),
        .ball_x(ball_x),
        .ball_y(ball_y),
        .blood(blood),
        .types(types),
        .starting(starting),
        .dead(dead)
    );

   initial begin
       $fsdbDumpfile("controll.fsdb");
       $fsdbDumpvars;
   end

    initial begin
        clk = 1;
        rst_n = 1'b1;
        for(i=0;i<7;i=i+1) begin
			for(j=0;j<9;j=j+1) begin
				types[i][j] = 0;
                blood[i][j] = 0;
			end
		end
        #(`CYCLE*0.5) rst_n = 1'b0;
        #(`CYCLE*2.0) rst_n = 1'b1;
        
        #(`CYCLE*1000000000000);
        
        #(`CYCLE) $finish;
    end

    always #(`CYCLE*0.5) clk = ~clk;

endmodule    

