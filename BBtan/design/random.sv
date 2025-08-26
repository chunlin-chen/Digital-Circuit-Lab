module random(
    input i_clk,
    input i_rst,
    input i_start,
    input []layer,
    output [3:0] new_type[0:6],
    output [10:0] new_blood[0:6],
    output finish
);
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
//state
parameter IDLE = 0;
parameter COUNT = 1;
parameter SET = 2;
parameter SORT = 3;
parameter FINISH = 4;

integer i,j;

reg [7:0] seed_r, seed_w;
reg [2:0] block_number_w, block_number_r;
reg [1:0] circle_r, circle_w;
reg [2:0] state_w, state_r;
reg [7:0] rand_num_w[0:9];
reg [7:0] rand_num_r[0:9];
reg [23:0] rand_num23_w, rand_num23_r;
reg [3:0] type_r[0:6];
reg [3:0] type_w[0:6];
reg [3:0] type_new[0:6];
reg [10:0] blood_r[0:6];
reg [10:0] blood_w[0:6];
reg [10:0] blood_new[0:6];
reg [4:0] bit_r, bit_w;
reg [2:0] cur_r, cur_w;
reg [3:0] i_r, i_w, j_r, j_w;
reg finish_w,finish_r;
reg rand_start_r, rand_start_w;
reg [9:0] rand_finish;
assign finish = finish_r;
assign new_type = type_new;
assign new_blood = blood_new;

genvar gv_i;
generate 
    for(gv_i=0;gv_i<10;gv_i=gv_i+1)begin
        random_number random(
            .i_clk(i_clk),
            .i_rst(i_rst),
            .i_start(rand_start_r)
            .i_seed(seed_r+gv_i),
            .o_random_out(rand_num_w[i]),
            .o_finish(rand_finish[i])
        );
    end
endgenerate
always @(*)begin
    case(state_r)
    IDLE:begin
        if(i_start)begin
            rand_start_w = 1;
        end
        if(rand_finish == {1'b1}*10)begin
            state_w = COUNT;
        end
        seed_w = seed_r + 1;
    end
    COUNT:begin
        if(rand_num_r[0][3:0]>12) block_number_w = 6;
        else if(rand_num_r[0][3:0]>9) block_number_w = 5;
        else if(rand_num_r[0][3:0]>5) block_number_w = 4;
        else if(rand_num_r[0][3:0]>3) block_number_w = 3;
        else if(rand_num_r[0][3:0]>1) block_number_w = 2;
        else block_number_w = 1;
        if(rand_num_r[0][7:4]>8 || block_number == 6) circle_w = 0;
        else if(rand_num_r[0][7:4]>5) circle_w = 3;
        else if(rand_num_r[0][7:4]>2) circle_w = 2;
        else circle_w = 1;
        state_w = SORT;
        cur_w = 1;
        bit_w = 0;
        rand_num23_w = {rand_num_r[1], rand_num_r[2], rand_num_r[3]};
    end
    SET:begin
        type_w[0] = ADD_BALL;
        blood_w[0] = 1;
        if(cur_r<=block_number_r)begin
            cur_w = cur_r+1;
            bit_w = bit_r+4;
            if(rand_num_r[1][bit_r+1:bit_r] == 0)begin
                type_w[cur_r] = {2'b01, rand_num23_r[bit_r+3:bit_r+2]};
            end
            else begin
                type_w[cur_r] = SQU;
            end
            blood_w[cur_r] = layer;
        end
        else begin
            if(circle_r != 0)begin
                case(circle_r)
                1:type_w[cur_r] = BOUNCE;
                2:type_w[cur_r] = LASER_HOR;
                3:type_w[cur_r] = LASER_VER;
                endcase
                blood_w[cur_r] = 11'b11111111111;
                for(i=cur_r+1;i<7;i=i+1)begin
                    type_w[i] = NONE;
                    blood_w[i] = 0;
                end
            end
            else begin
                for(i=cur_r;i<7;i=i+1)begin
                    type_w[i] = NONE;
                    blood_w[i] = 0;
                end
            end
            state_w = SORT;
            i_w = 5;
            j_w = 4;
        end
    end
    SORT:begin
        if(rand_num_r[i_r]>=rand_num_r[j_r]) rand_num_w[i_r] = rand_num_r[i_r]+1;
        if(j_r+1<i_r) j_w = j_r+1;
        else if(i_r+1<10)begin
            j_w = 4;
            i_w = i_r+1;
        end
        else begin
            state_w = FINISH;
            for(i=0;i<7;i=i+1)begin
                type_new[i] = type_r[rand_num_r[i+4]];
                blood_new[i] = blood_r[rand_num_r[i+4]];
            end
            finish_w = 1;
        end
    end
    FINISH:begin
        state_w = IDLE;
        finish_w = 0;
    end
    endcase
end
always @(posedge i_clk or negedge i_rst)begin
    if(!i_rst)begin
        seed_r <= 0;
        state_r <= IDLE;
        bit_r <= 0;
        cur_r <= 1;
        i_r <= 3;
        j_r <= 2;
        for(i=0;i<7;i=i+1)begin
            type_r[i] <= 0;
            blood_r[i] <= 0;
        end
        for(i=0;i<8;i=i+1)begin
            rand_num_r[i] <= 0;
        end
        finish_r <= 0;
        rand_start_r <= 0;
        block_number_r <= 0;
        circle_r <= 0;
    end
    else begin
        seed_r <= seed_w;
        state_r <= state_w;
        bit_r <= bit_w;
        cur_r <= cur_w;
        i_r <= i_w;
        j_r <= j_w;
        type_r <= type_w;
        blood_r <= blood_w;
        rand_num_r = rand_num_w;
        finish_r <= finish_w;
        rand_start_r <= rand_start_w;
        block_number_r <= block_number_w;
        circle_r <= circle_w;
    end

end
endmodule