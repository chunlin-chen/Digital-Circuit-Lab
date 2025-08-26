`timescale 1ns/10ps
`define CYCLE   10
`define HCYCLE  5

module move_tb;
    reg [3:0]  types  [0:6][0:8];
	reg [10:0] blood [0:6][0:8];
	reg finish_r, finish_w;
	reg [19:0]  x_w,x_r;
	reg [19:0]  x_pre_w,x_pre_r;
	reg [19:0]  y_w,y_r;
	reg [19:0]  y_pre_w,y_pre_r,;
	reg blood_minus [0:6][0:8];
    reg clk, rst_n;
    integer i,j;
    
    move move(
        .types(types),
	    .blood(blood),
	    .finish(finish_r),
	    .x(x_r),
	    .x_pre(x_pre_r),
	    .y(y_r),
	    .y_pre(y_pre_r), 
	    .blood_minus(blood_minus),
	    .finish_nxt(finish_w),
	    .x_nxt(x_w),
	    .x_pre_nxt(x_pre_w),
	    .y_nxt(y_w),
	    .y_pre_nxt(y_pre_w)
    );

   initial begin
       $fsdbDumpfile("move.fsdb");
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

    always @(posedge clk or negedge rst_n) begin
        if(!rst_n) begin
            finish_r <= 0;
            x_r <= 1;
            x_pre_r <= 0;
            y_r <= 1;
            y_pre_r <= 0;
        end
        else begin
            finish_r <= finish_w;
            x_r <= x_w;
            x_pre_r <= x_pre_w;
            y_r <= y_w;
            y_pre_r <= y_pre_w;
        end
        
    end

    always #(`CYCLE*0.5) clk = ~clk;

endmodule    

