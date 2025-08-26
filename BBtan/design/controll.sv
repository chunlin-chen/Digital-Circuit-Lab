module controll 
#(
    parameter n=19,
    parmeter ball=30
)
(
    input i_clk,
    input i_clk_fast,
    input i_rst,
    input start,
    input restart,
    input shoot,
    input [7:0] angle,
    output [n:0] ball_x[0:ball-1],
    output [n:0] ball_y[0:ball-1],
    output signed [10:0] blood[0:6][0:8],
    output [3:0] types[0:6][0:8],
    output [n:0] starting,
    output dead
);

//state
parameter IDLE = 0;
parameter READY = 1;
parameter MOVING = 2;
parameter DEAD = 3;
//block type
parameter NONE = 4'b0000;
parameter SQU = 4'b0001;
parameter TRI_1 = 4'b0100;
parameter TRI_2 = 4'b0101;
parameter TRI_3 = 4'b0110;
parameter TRI_4 = 4'b0111;
parameter ADD_BALL = 4'b1000;
parameter BOUNCE = 4'b1001;
parameter LASER_VER = 4'b1010;
parameter LASER_HOR = 4'b1011;
//size
parameter unit = 63000;
parameter ball_size = 8000;
parameter circle_size = 15000;
parameter boundary_hor = 7*unit;
parameter boundary_ver = 9*unit;

integer i, j, k;
reg start_move_r, start_move_w;
reg [1:0] state_r, state_w;
reg [10:0] balls_r, balls_w;
reg [3:0] type_r [0:6][0:8], type_w [0:6][0:8];
reg signed [10:0] blood_r [0:6][0:8], blood_w [0:6][0:8], blood_temp_r[0:6][0:8], blood_temp_w[0:6][0:8];
reg [n:0] ball_x_r [0:ball-1], ball_x_w[0:ball-1], ball_y_r [0:ball-1], ball_y_w[0:ball-1];
reg [n:0] ball_x_pre_r [0:ball-1], ball_x_pre_w[0:ball-1], ball_y_pre_r [0:ball-1], ball_y_pre_w[0:ball-1];
reg [ball-1:0] finish_r, finish_w;
reg dead_r, dead_w;
reg [4:0] layer_r, layer_w;
reg random_start_r, random_start_w, random_finish; 
reg [10:0] counter_r, counter_w;
reg [8:0] blood_minus[0:ball-1][0:6];
reg [3:0] new_type;
reg [10:0] new_blood;
reg [n:0] starting_r, starting_w;
reg [6:0] cos, sin;

assign ball_x = ball_x_r;
assign ball_y = ball_y_r;
assign blood = blood_r;
assign types = type_r;
assign dead = dead_r;

genvar gv_i;
generate
    for(gv_i=0; gv_i<balls_r; gv_i=gv_i+1)begin
        move #(.n(n)) move_inst(
            .types(type_r),
            .blood(blood_r),
            .finish(finish_r[gv_i]),
            .x(ball_x_r[gv_i]),
            .x_pre(ball_x_pre_r[gv_i]),
            .y(ball_y_r[gv_i]),
            .y_pre(ball_y_pre_w[gv_i]),
            .blood_minus(blood_minus[gv_i]),
            .finish_nxt(finish_w[gv_i]),
            .x_nxt(ball_x_w[gv_i]),
            .x_pre_nxt(ball_x_pre_w[gv_i]),
            .y_nxt(ball_y_w[gv_i]),
            .y_pre_nxt(ball_y_pre_w[gv_i])
        );
    end
endgenerate

random random_inst(
    .i_clk(i_clk_fast),
    .i_rst(i_rst),
    .i_start(random_start_r),
    .layer(layer_r),
    .new_type(new_type),
    .new_blood(new_blood),
    .finish(random_finish)
);

sin_cos sin_cos_inst(
    .clock(i_clk_fast),
    .i_angle(angle),
    .Cos(cos),
    .Sin(sin)
);

always @(*)begin
    case(state_r)
    IDLE:begin
        if(start)begin
            state_w = READY;
        end
    end
    READY:begin
        if(shoot)begin
            state_w = MOVING;
            for(i=0;i<balls_r;i=i+1)begin
                finish_w[i] = 0;
                ball_y_w[i] = unit*9+sin;
                ball_x_w[i] = starting_r+cos;
                ball_y_pre_w[i] = unit*9;
                ball_x_pre_w[i] = starting_r;
            end
        end
        for(i=0;i<7;i=i+1)begin
            if(blood_r[i][8]>0 && type_r[i][8][3:2] != 2'b01)begin
                state_w = DEAD;
                dead_w = 1;
            end
        end
        random_start_w = 0;
    end
    MOVING:begin
        if(finish_r == {1'b1}*ball)begin 
            state_w = READY;
            start_move_w = 0;
            finish_w = {1'b0}*ball;
            for(i=0;i<7;i=i+1)begin
                for(j=2;j<9;j=j+1)begin
                    type_w[i][j] = type_r[i][j-1];
                    blood_w[i][j] = blood_r[i][j-1];
                    if(blood_r[i][j-1] != 11'b11111111111 and type_r[i][j-1][3:2] == 2'b10 and type_r[i][j-1][1:0] != 2'b00)begin
                        type_w[i][j] = NONE;
                        blood_w[i][j] = 0;
                    end
                    if(j==8 and type_r[i][j-1][3:2] == 2'b10)begin
                        type_w[i][j] = NONE;
                        blood_w[i][j] = 0;
                    end
                end
            end
            for(i=0;i<7;i=i+1)begin
                type_w[i][1] = new_type[i];
                blood_w[i][1] = new_blood[i];
            end
            random_start_w = 1;
        end
        if(counter_r<ball)begin
            counter_w = counter_r + 1;
            for(i=0;i<7;i=i+1)begin
                for(j=0;j<9;j=j+1)begin
                    blood_temp_w[i][j] = blood_temp_r[i][j] + blood_minus[counter_r][i][j];
                    if(blood_minus[counter_r][i][j]==1 && type_r[i][j]==ADD_BALL)begin
                        type_w = NONE;
                        balls_w = balls_r + 1;
                    end
                end
            end
        end
        else begin
            blood_w = blood_r - blood_temp_r;
        end 
        
    end
    DEAD:begin
        if(restart)begin
            //clear
            dead_w = 0;
        end
    end
    endcase
end

always @(posedge i_clk or negedge i_rst)begin
    if(!i_rst)begin
        start_move_r <= 0;
        state_r <= IDLE;
        balls_r <= 0;
        random_start_r <= 0;
        for(i=0;i<7;i=i+1)begin
            for(j=0;j<9;j=j+1)begin
                type_r <= NONE;
                blood_r <= 0;
            end
        end
        for(i=0;i<ball;i=i+1)begin
            ball_x_r <= unit*3.5;
            ball_y_r <= unit*9;
            ball_x_pre_w <= unit*3.5;
            ball_y_pre_w <= unit*9;
        end
        layer_r <= 1;
        starting_r <= unit*3.5;
    end
    else begin
        start_move_r <= start_move_w;
        state_r <= state_w;
        balls_r <= balls_w;
        random_start_r <= random_start_w;
        type_r <= type_w;
        blood_r <= blood_w;
        layer_r <= layer_w;
        ball_x_r <= ball_x_w;
        ball_y_r <= ball_y_w;
        ball_x_pre_r <= ball_x_pre_w;
        ball_y_pre_r <= ball_y_pre_w;
        starting_r <= starting_w;
    end
end
always @(posedge i_clk_fast or posedge i_clk)begin
    if(i_clk)begin
        counter_r <= 0;
        for(i=0;i<7;i=i+1)begin
            for(j=0;j<9;j=j+1)begin
                blood_temp_r[i][j] = 0;
            end 
        end
        
    end
    else begin
        counter_r <= counter_w;
        blood_temp_r <= blood_temp_w;
    end
end
endmodule