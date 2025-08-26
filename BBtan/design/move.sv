module move 
#(
	parameter n = 19//座標的bit數
)
(
	input  [3:0]  types  [0:6][0:8],
	input  [10:0] blood [0:6][0:8],
	input finish,
	input  [n:0]  x,
	input  [n:0]  x_pre,
	input  [n:0]  y,
	input  [n:0]  y_pre, 
	output blood_minus [0:6][0:8],
	output finish_nxt,
	output [n:0]  x_nxt,
	output [n:0]  x_pre_nxt,
	output [n:0]  y_nxt,
	output [n:0]  y_pre_nxt,
);

// block
parameter NONE = 4'b0000;
parameter SQU = 4'b0001;
parameter TRI1 = 4'b0100;
parameter TRI2 = 4'b0101;
parameter TRI3 = 4'b0110;
parameter TRI4 = 4'b0111;
parameter ADD_BALL = 4'b1000;
parameter BOUNCE = 4'b1001;
parameter LASER_VER = 4'b1010;
parameter LASER_HOR = 4'b1011;

parameter unit = 63000;
parameter ball_size = 8000;
parameter circle_size = 15000;
parameter boundary_hor = 7*unit;
parameter boundary_ver = 9*unit;

reg [10:0] x_temp;
reg [10:0] y_temp;
reg [2:0] x_index_left;
reg [2:0] x_index_right;
reg [3:0] y_index_up;
reg [3:0] y_index_down;
reg [10:0] x_circle;
reg [10:0] y_circle;

integer i;
integer j;

// ===== Combinational Circuits =====
always @(*) begin
	// no collision
	x_temp = 2*$signed(x) - $signed(x_pre);
	y_temp = 2*$signed(y) - $signed(y_pre);
	x_index_left = ($signed(x_temp) - ball_size)/unit;
	x_index_right = ($signed(x_temp) + ball_size)/unit;
	y_index_up = ($signed(y_temp) - ball_size)/unit;
	y_index_down = ($signed(y_temp) + ball_size)/unit;

	if(finish) begin
		finish_nxt = 1;
		x_nxt = x;
		x_pre_nxt = x_pre;
		y_nxt = y;
		y_pre_nxt = y_pre;
		for(i=0;i<7;i=i+1) begin
			for(j=0;j<9;j=j+1) begin
				blood_minus[i][j] = 0;
			end
		end
	end
	else begin
		if(($signed(y_temp)+ball_size)>= boundary_ver) begin
			// end
			finish_nxt = 1;
			x_nxt = x_temp;
			x_pre_nxt = x;
			y_nxt = y_temp;
			y_pre_nxt = y;
			for(i=0;i<7;i=i+1) begin
				for(j=0;j<9;j=j+1) begin
					blood_minus[i][j] = 0;
				end
			end			
		end
		else if(($signed(y_temp)-ball_size) <= 0) begin
			// y boundary condition
			finish_nxt = 0;
			x_nxt = x_temp;
			x_pre_nxt = x;
			y_nxt = y_pre;
			y_pre_nxt = y;
			for(i=0;i<7;i=i+1) begin
				for(j=0;j<9;j=j+1) begin
					blood_minus[i][j] = 0;
				end
			end			
		end
		else if((($signed(x_temp) - ball_size)<= 0) || ($signed(x_temp) + ball_size >= boundary_hor)) begin
			// x boundary condition 
			finish_nxt = 0;
			x_nxt = x_pre;
			x_pre_nxt = x;
			y_nxt = y_temp;
			y_pre_nxt = y;
			for(i=0;i<7;i=i+1) begin
				for(j=0;j<9;j=j+1) begin
					blood_minus[i][j] = 0;
				end
			end			
		end
		else if(x_index_left==x_index_right && y_index_up==y_index_down) begin
			// in 1 block
			finish_nxt = 0;
			if(blood[x_index_left][y_index_up] != 0) begin
				// collision
				case(types[x_index_left][y_index_up])
				TRI1: begin
					if(($signed(x_temp)%unit) >= ($signed(y_temp)%unit)-11) begin
						// collision
						if((($signed(x) - $signed(x_pre)) >= 0) && (($signed(y) - $signed(y_pre)) <= 0)) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_temp);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_temp) - $signed(x);
							y_pre_nxt = y_temp;
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y_temp) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_temp) - $signed(x);
							y_pre_nxt = y_temp;
						end
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end		
				end
				TRI2: begin
					if(($signed(x_temp)%unit) + ($signed(y_temp)%unit) +11  <= unit) begin
						// collision
						if((($signed(x) - $signed(x_pre)) <= 0) && (($signed(y) - $signed(y_pre)) <= 0)) begin
							x_nxt = $signed(x_temp) + $signed(y_temp) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_temp);
							y_pre_nxt = y_temp;
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y_temp) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_temp) - $signed(x);
							y_pre_nxt = y_temp;
						end
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end
					
				end
				TRI3: begin
					if(($signed(x_temp)%unit) <= ($signed(y_temp)%unit) -11) begin
						// collision
						if((($signed(x) - $signed(x_pre)) <= 0) && (($signed(y) - $signed(y_pre)) >= 0)) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_temp);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_temp);
							y_pre_nxt = y_temp;
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y_temp) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_temp);
							y_pre_nxt = y_temp;
						end
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end	
					
				end
				TRI4: begin
					if(($signed(x_temp)%unit) + ($signed(y_temp)%unit) +11  >= unit) begin
						// collision
						if((($signed(x) - $signed(x_pre)) <= 0) && (($signed(y) - $signed(y_pre)) <= 0)) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_temp);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_temp) - $signed(x);
							y_pre_nxt = y_temp;
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y_temp) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_temp) - $signed(x);
							y_pre_nxt = y_temp;
						end
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end		
				end
				ADD_BALL: begin
					if((($signed(x_temp)%unit)-(unit/2))^2 + (($signed(y_temp)%unit)-(unit/2))^2 <= (ball_size + circle_size)) begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end					
				end
				BOUNCE: begin
					if((($signed(x_temp)%unit)-(unit/2))^2 + (($signed(y_temp)%unit)-(unit/2))^2 <= (ball_size + circle_size)) begin
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end	
					
				end
				LASER_HOR: begin
					if((($signed(x_temp)%unit)-(unit/2))^2 + (($signed(y_temp)%unit)-(unit/2))^2 <= (ball_size + circle_size)) begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end					
				end
				LASER_VER: begin
					if((($signed(x_temp)%unit)-(unit/2))^2 + (($signed(y_temp)%unit)-(unit/2))^2 <= (ball_size + circle_size)) begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end						
				end
				default: begin
					x_nxt = x_temp;
					x_pre_nxt = x;
					y_nxt = y_temp;
					y_pre_nxt = y;
					for(i=0;i<7;i=i+1) begin
						for(j=0;j<9;j=j+1) begin
							blood_minus[i][j] = 0;
						end
					end	
				end
				endcase
			end
			else begin
				// no collision
				x_nxt = x_temp;
				x_pre_nxt = x;
				y_nxt = y_temp;
				y_pre_nxt = y;
				for(i=0;i<7;i=i+1) begin
					for(j=0;j<9;j=j+1) begin
						blood_minus[i][j] = 0;
					end
				end	
			end
		end
		else if(x_index_left==x_index_right && y_index_up!=y_index_down) begin
			// in 2 block
			// y direction
			finish_nxt = 0;
			if(y > y_pre) begin
				case(types[x_index_left][y_index_down])
				SQU: begin
					x_nxt = x_temp;
					x_pre_nxt = x;
					y_nxt = y_pre;
					y_pre_nxt = y;
					for(i=0;i<7;i=i+1) begin
						for(j=0;j<9;j=j+1) begin
							if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
							else blood_minus[i][j] = 0;
						end
					end			
				end
				TRI1: begin
					x_nxt = x_temp;
					x_pre_nxt = x;
					y_nxt = y_pre;
					y_pre_nxt = y;
					for(i=0;i<7;i=i+1) begin
						for(j=0;j<9;j=j+1) begin
							if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
							else blood_minus[i][j] = 0;
						end
					end	
				end
				TRI2: begin
					x_nxt = x_temp;
					x_pre_nxt = x;
					y_nxt = y_pre;
					y_pre_nxt = y;
					for(i=0;i<7;i=i+1) begin
						for(j=0;j<9;j=j+1) begin
							if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
							else blood_minus[i][j] = 0;
						end
					end	
				end
				TRI3: begin
					if(($signed(x_temp)%unit) <= ($signed(y_temp)%unit) -11) begin
						// collision
						if((($signed(x) - $signed(x_pre)) <= 0) && (($signed(y) - $signed(y_pre)) >= 0)) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_temp);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_temp);
							y_pre_nxt = y_temp;
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y_temp) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_temp);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
					end
					else if(types[x_index_left][y_index_up] == TRI1) begin
						if(($signed(x_temp)%unit) <= ($signed(y_temp)%unit) -11) begin
						// collision
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_temp);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_temp);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						else begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end	
					
				end
				TRI4: begin
					if(($signed(x_temp)%unit) + ($signed(y_temp)%unit) +11  >= unit) begin
						// collision
						if((($signed(x) - $signed(x_pre)) <= 0) && (($signed(y) - $signed(y_pre)) <= 0)) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_temp);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_temp) - $signed(x);
							y_pre_nxt = y_temp;
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y_temp) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_temp) - $signed(x);
							y_pre_nxt = y_temp;
						end
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					else if(types[x_index_left][y_index_up] == TRI3) begin
						if(($signed(x_temp)%unit) <= ($signed(y_temp)%unit) -11) begin
						// collision
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_temp);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_temp);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						else begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end		
				end
				ADD_BALL: begin
					if((($signed(x_temp)%unit)-(unit/2))^2 + (($signed(y_temp)%unit)-(unit/2))^2 <= (ball_size + circle_size)) begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end					
				end
				BOUNCE: begin
					if((($signed(x_temp)%unit)-(unit/2))^2 + (($signed(y_temp)%unit)-(unit/2))^2 <= (ball_size + circle_size)) begin
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end	
					
				end
				LASER_HOR: begin
					if((($signed(x_temp)%unit)-(unit/2))^2 + (($signed(y_temp)%unit)-(unit/2))^2 <= (ball_size + circle_size)) begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end					
				end
				LASER_VER: begin
					if((($signed(x_temp)%unit)-(unit/2))^2 + (($signed(y_temp)%unit)-(unit/2))^2 <= (ball_size + circle_size)) begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end						
				end
				default: begin
					x_nxt = x_temp;
					x_pre_nxt = x;
					y_nxt = y_temp;
					y_pre_nxt = y;
					for(i=0;i<7;i=i+1) begin
						for(j=0;j<9;j=j+1) begin
							blood_minus[i][j] = 0;
						end
					end	
				end
				endcase
			end
			else begin
				case(typesp[x_index_left][y_index_up])
				SQU: begin
					x_nxt = x_temp;
					x_pre_nxt = x;
					y_nxt = y_pre;
					y_pre_nxt = y;
					for(i=0;i<7;i=i+1) begin
						for(j=0;j<9;j=j+1) begin
							if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
							else blood_minus[i][j] = 0;
						end
					end			
				end
				TRI1: begin
					if(($signed(x_temp)%unit) >= ($signed(y_temp)%unit)-11) begin
						// collision
						if((($signed(x) - $signed(x_pre)) >= 0) && (($signed(y) - $signed(y_pre)) <= 0)) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_temp);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_temp) - $signed(x);
							y_pre_nxt = y_temp;
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y_temp) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_temp) - $signed(x);
							y_pre_nxt = y_temp;
						end
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end		
				end
				TRI2: begin
					if(($signed(x_temp)%unit) + ($signed(y_temp)%unit) +11  <= unit) begin
						// collision
						if((($signed(x) - $signed(x_pre)) <= 0) && (($signed(y) - $signed(y_pre)) <= 0)) begin
							x_nxt = $signed(x_temp) + $signed(y_temp) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_temp);
							y_pre_nxt = y_temp;
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y_temp) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_temp) - $signed(x);
							y_pre_nxt = y_temp;
						end
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					else if(types[x_index_left][y_index_up] == TRI4) begin
						if(($signed(x_temp)%unit) <= ($signed(y_temp)%unit) -11) begin
						// collision
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_temp);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_temp);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						else begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end		
				end
				TRI3: begin
					x_nxt = x_temp;
					x_pre_nxt = x;
					y_nxt = y_pre;
					y_pre_nxt = y;
					for(i=0;i<7;i=i+1) begin
						for(j=0;j<9;j=j+1) begin
							if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
							else blood_minus[i][j] = 0;
						end
					end	
				end
				TRI4: begin
					x_nxt = x_temp;
					x_pre_nxt = x;
					y_nxt = y_pre;
					y_pre_nxt = y;
					for(i=0;i<7;i=i+1) begin
						for(j=0;j<9;j=j+1) begin
							if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
							else blood_minus[i][j] = 0;
						end
					end	
				end
				ADD_BALL: begin
					if((($signed(x_temp)%unit)-(unit/2))^2 + (($signed(y_temp)%unit)-(unit/2))^2 <= (ball_size + circle_size)) begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end					
				end
				BOUNCE: begin
					if((($signed(x_temp)%unit)-(unit/2))^2 + (($signed(y_temp)%unit)-(unit/2))^2 <= (ball_size + circle_size)) begin
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end	
					
				end
				LASER_HOR: begin
					if((($signed(x_temp)%unit)-(unit/2))^2 + (($signed(y_temp)%unit)-(unit/2))^2 <= (ball_size + circle_size)) begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end					
				end
				LASER_VER: begin
					if((($signed(x_temp)%unit)-(unit/2))^2 + (($signed(y_temp)%unit)-(unit/2))^2 <= (ball_size + circle_size)) begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end						
				end
				default: begin
					x_nxt = x_temp;
					x_pre_nxt = x;
					y_nxt = y_temp;
					y_pre_nxt = y;
					for(i=0;i<7;i=i+1) begin
						for(j=0;j<9;j=j+1) begin
							blood_minus[i][j] = 0;
						end
					end	
				end
				endcase
			end
		end
		else if(x_index_left!=x_index_right && y_index_up==y_index_down) begin
			// in 2 blocks
			// x direction
			finish_nxt = 0;
			if(x > x_pre) begin
				case(types[x_index_right][y_index_down])
				SQU: begin
					x_nxt = x_pre;
					x_pre_nxt = x;
					y_nxt = y_temp;
					y_pre_nxt = y;
					for(i=0;i<7;i=i+1) begin
						for(j=0;j<9;j=j+1) begin
							if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
							else blood_minus[i][j] = 0;
						end
					end			
				end
				TRI1: begin
					if(($signed(x_temp)%unit) >= ($signed(y_temp)%unit)-11) begin
						// collision
						if((($signed(x) - $signed(x_pre)) >= 0) && (($signed(y) - $signed(y_pre)) <= 0)) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_temp);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_temp) - $signed(x);
							y_pre_nxt = y_temp;
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y_temp) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_temp) - $signed(x);
							y_pre_nxt = y_temp;
						end
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					else if(types[x_index_left][y_index_up] == TRI3) begin
						if(($signed(x_temp)%unit) <= ($signed(y_temp)%unit) -11) begin
						// collision
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_temp);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_temp);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						else begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end	
					
				end
				TRI2: begin
					x_nxt = x_pre;
					x_pre_nxt = x;
					y_nxt = y_temp;
					y_pre_nxt = y;
					for(i=0;i<7;i=i+1) begin
						for(j=0;j<9;j=j+1) begin
							if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
							else blood_minus[i][j] = 0;
						end
					end			
				end
				TRI3: begin
					x_nxt = x_pre;
					x_pre_nxt = x;
					y_nxt = y_temp;
					y_pre_nxt = y;
					for(i=0;i<7;i=i+1) begin
						for(j=0;j<9;j=j+1) begin
							if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
							else blood_minus[i][j] = 0;
						end
					end			
				end
				TRI4: begin
					if(($signed(x_temp)%unit) + ($signed(y_temp)%unit) +11  >= unit) begin
						// collision
						if((($signed(x) - $signed(x_pre)) <= 0) && (($signed(y) - $signed(y_pre)) <= 0)) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_temp);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_temp) - $signed(x);
							y_pre_nxt = y_temp;
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y_temp) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_temp) - $signed(x);
							y_pre_nxt = y_temp;
						end
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end	
				end
				ADD_BALL: begin
					if((($signed(x_temp)%unit)-(unit/2))^2 + (($signed(y_temp)%unit)-(unit/2))^2 <= (ball_size + circle_size)) begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end					
				end
				BOUNCE: begin
					if((($signed(x_temp)%unit)-(unit/2))^2 + (($signed(y_temp)%unit)-(unit/2))^2 <= (ball_size + circle_size)) begin
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end					
				end
				LASER_HOR: begin
					if((($signed(x_temp)%unit)-(unit/2))^2 + (($signed(y_temp)%unit)-(unit/2))^2 <= (ball_size + circle_size)) begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(j==y_index_down) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end					
				end
				LASER_VER: begin
					if((($signed(x_temp)%unit)-(unit/2))^2 + (($signed(y_temp)%unit)-(unit/2))^2 <= (ball_size + circle_size)) begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_right) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end						
				end
				default: begin
					x_nxt = x_temp;
					x_pre_nxt = x;
					y_nxt = y_temp;
					y_pre_nxt = y;
					for(i=0;i<7;i=i+1) begin
						for(j=0;j<9;j=j+1) begin
							blood_minus[i][j] = 0;
						end
					end	
				end
				endcase
			end
			else begin
				case(typesp[x_index_left][y_index_down])
				SQU: begin
					x_nxt = x_pre;
					x_pre_nxt = x;
					y_nxt = y_temp;
					y_pre_nxt = y;
					for(i=0;i<7;i=i+1) begin
						for(j=0;j<9;j=j+1) begin
							if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
							else blood_minus[i][j] = 0;
						end
					end			
				end
				TRI1: begin
					x_nxt = x_pre;
					x_pre_nxt = x;
					y_nxt = y_temp;
					y_pre_nxt = y;
					for(i=0;i<7;i=i+1) begin
						for(j=0;j<9;j=j+1) begin
							if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
							else blood_minus[i][j] = 0;
						end
					end			
				end
				TRI2: begin
					if(($signed(x_temp)%unit) + ($signed(y_temp)%unit) +11  <= unit) begin
						// collision
						if((($signed(x) - $signed(x_pre)) <= 0) && (($signed(y) - $signed(y_pre)) <= 0)) begin
							x_nxt = $signed(x_temp) + $signed(y_temp) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_temp);
							y_pre_nxt = y_temp;
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y_temp) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_temp) - $signed(x);
							y_pre_nxt = y_temp;
						end
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end
				end
				TRI3: begin
					if(($signed(x_temp)%unit) <= ($signed(y_temp)%unit) -11) begin
						// collision
						if((($signed(x) - $signed(x_pre)) <= 0) && (($signed(y) - $signed(y_pre)) >= 0)) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_temp);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_temp);
							y_pre_nxt = y_temp;
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y_temp) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_temp);
							y_pre_nxt = y_temp;
						end
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end					
				end
				TRI4: begin
					x_nxt = x_pre;
					x_pre_nxt = x;
					y_nxt = y_temp;
					y_pre_nxt = y;
					for(i=0;i<7;i=i+1) begin
						for(j=0;j<9;j=j+1) begin
							if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
							else blood_minus[i][j] = 0;
						end
					end			
				end
				ADD_BALL: begin
					if((($signed(x_temp)%unit)-(unit/2))^2 + (($signed(y_temp)%unit)-(unit/2))^2 <= (ball_size + circle_size)) begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end					
				end
				BOUNCE: begin
					if((($signed(x_temp)%unit)-(unit/2))^2 + (($signed(y_temp)%unit)-(unit/2))^2 <= (ball_size + circle_size)) begin
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end					
				end
				LASER_HOR: begin
					if((($signed(x_temp)%unit)-(unit/2))^2 + (($signed(y_temp)%unit)-(unit/2))^2 <= (ball_size + circle_size)) begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(j==y_index_down) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end					
				end
				LASER_VER: begin
					if((($signed(x_temp)%unit)-(unit/2))^2 + (($signed(y_temp)%unit)-(unit/2))^2 <= (ball_size + circle_size)) begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					else begin
						// no collision
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end						
				end
				default: begin
					x_nxt = x_temp;
					x_pre_nxt = x;
					y_nxt = y_temp;
					y_pre_nxt = y;
					for(i=0;i<7;i=i+1) begin
						for(j=0;j<9;j=j+1) begin
							blood_minus[i][j] = 0;
						end
					end	
				end
				endcase
			end
		end
		else begin
			// in 4 blocks
			finish_nxt = 0;
			if(x >= x_pre && y <= y_pre) begin
				if(blood[x_index_left][y_index_up] !=0 && blood[x_index_right][y_index_up] != 0) begin
					case(types[x_index_left][y_index_up]) 
					SQU: begin
						case(types[x_index_right][y_index_up])
						SQU: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI3: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI4: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						default: begin
							if(($signed(y_pre) - $signed(y)) > ($signed(x) - $signed(x_pre))) begin
								x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
								x_pre_nxt = x_temp;
								y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
								y_pre_nxt = y_temp;
								for(i=0;i<7;i=i+1) begin
									for(j=0;j<9;j=j+1) begin
										if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
										else blood_minus[i][j] = 0;
									end
								end
							end
							else begin
								x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
								x_pre_nxt = x_temp;
								y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
								y_pre_nxt = y_temp;
								for(i=0;i<7;i=i+1) begin
									for(j=0;j<9;j=j+1) begin
										if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
										else blood_minus[i][j] = 0;
									end
								end

							end
						end
						endcase
					end
					TRI1: begin
						if(($signed(y_pre) - $signed(y)) > ($signed(x) - $signed(x_pre))) begin
								x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
								x_pre_nxt = x_temp;
								y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
								y_pre_nxt = y_temp;
								for(i=0;i<7;i=i+1) begin
									for(j=0;j<9;j=j+1) begin
										if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
										else blood_minus[i][j] = 0;
									end
								end
							end
						else begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
					end
					TRI3: begin
						case(types[x_index_right][y_index_up])
						SQU: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI3: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI4: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						default: begin
							if(($signed(y_pre) - $signed(y)) > ($signed(x) - $signed(x_pre))) begin
								x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
								x_pre_nxt = x_temp;
								y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
								y_pre_nxt = y_temp;
								for(i=0;i<7;i=i+1) begin
									for(j=0;j<9;j=j+1) begin
										if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
										else blood_minus[i][j] = 0;
									end
								end
							end
							else begin
								x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
								x_pre_nxt = x_temp;
								y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
								y_pre_nxt = y_temp;
								for(i=0;i<7;i=i+1) begin
									for(j=0;j<9;j=j+1) begin
										if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
										else blood_minus[i][j] = 0;
									end
								end
							end
						end
						endcase
					end
					TRI4: begin
						case(types[x_index_right][y_index_up])
						SQU: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI3: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI4: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						default: begin
							if(($signed(y_pre) - $signed(y)) > ($signed(x) - $signed(x_pre))) begin
								x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
								x_pre_nxt = x_temp;
								y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
								y_pre_nxt = y_temp;
								for(i=0;i<7;i=i+1) begin
									for(j=0;j<9;j=j+1) begin
										if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
										else blood_minus[i][j] = 0;
									end
								end
							end
							else begin
								x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
								x_pre_nxt = x_temp;
								y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
								y_pre_nxt = y_temp;
								for(i=0;i<7;i=i+1) begin
									for(j=0;j<9;j=j+1) begin
										if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
										else blood_minus[i][j] = 0;
									end
								end

							end
						end
						endcase
					end
					default: begin
						case(types[x_index_right][y_index_up])
						SQU: begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI2: begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI3: begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI4: begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						default: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									blood_minus[i][j] = 0;
								end
							end	
						end
						endcase
					end
					endcase
				end
				else if(blood[x_index_right][y_index_up] !=0 && blood[x_index_right][y_index_down] != 0) begin
					case(types[x_index_right][y_index_up])
					SQU: begin
						case(types[x_index_right][y_index_down])
						SQU: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end		
						end
						TRI2: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI3: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						default: begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						endcase
					end
					TRI2: begin
						case(types[x_index_right][y_index_down])
						SQU: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end		
						end
						TRI2: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI3: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						default: begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						endcase
					end
					TRI3: begin
						case(types[x_index_right][y_index_down])
						SQU: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end		
						end
						TRI2: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI3: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						default: begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						endcase
					end
					TRI4: begin
						case(types[x_index_right][y_index_down])
						SQU: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end		
						end
						TRI2: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI3: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						default: begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						endcase
					end
					default: begin
						case(types[x_index_right][y_index_down])
						SQU: begin
							x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI1: begin
							x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI2: begin
							x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI3: begin
							x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						default: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									blood_minus[i][j] = 0;
								end
							end
						end
						endcase
					end
					endcase
				end
				else if(blood[x_index_left][y_index_up] !=0) begin
					case(types[x_index_left][y_index_up])
					SQU: begin
						if($signed(y_pre) - $signed(y) >= $signed(x) - $signed(x_pre)) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end

						end
					end
					TRI1: begin
						if($signed(y_pre) - $signed(y) >= $signed(x) - $signed(x_pre)) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end

						end
					end
					TRI3: begin
						if($signed(y_pre) - $signed(y) >= $signed(x) - $signed(x_pre)) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end

						end
					end
					TRI4: begin
						if($signed(y_pre) - $signed(y) >= $signed(x) - $signed(x_pre)) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end

						end
					end
					default: begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end
					end
					endcase
				end
				else if(blood[x_index_right][y_index_down] != 0) begin
					case(types[x_index_right][y_index_down])
					SQU: begin
						if($signed(y_pre) - $signed(y) >= $signed(x) - $signed(x_pre)) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end

						end
					end
					TRI1: begin
						if($signed(y_pre) - $signed(y) >= $signed(x) - $signed(x_pre)) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
					end
					TRI2: begin
						if($signed(y_pre) - $signed(y) >= $signed(x) - $signed(x_pre)) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end

						end
					end
					TRI3: begin
						if($signed(y_pre) - $signed(y) >= $signed(x) - $signed(x_pre)) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i== x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end

						end
					end
					default: begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end
					end
					endcase
				end
				else if(blood[x_index_right][y_index_up] != 0) begin
					case(types[x_index_right][y_index_up])
					SQU: begin
						x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i== x_index_right && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					TRI2: begin
						x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i== x_index_right && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					TRI3: begin
						x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i== x_index_right && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					TRI4: begin
						x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i== x_index_right && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					default: begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end
					end
					endcase
				end
				else begin
					// no collision
					x_nxt = x_temp;
					x_pre_nxt = x;
					y_nxt = y_temp;
					y_pre_nxt = y;
					for(i=0;i<7;i=i+1) begin
						for(j=0;j<9;j=j+1) begin
							blood_minus[i][j] = 0;
						end
					end
				end
			end
			else if(x >= x_pre && y > y_pre) begin
				if(blood[x_index_left][y_index_down] !=0 && blood[x_index_right][y_index_down] != 0) begin
					case(types[x_index_left][y_index_down])
					SQU: begin
						case(types[x_index_right][y_index_down])
						SQU: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end		
						end
						TRI1: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI2: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						default: begin
							if($signed(y) - $signed(y_pre) > $signed(x) - $signed(x_pre)) begin
								x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
								x_pre_nxt = x_temp;
								y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
								y_pre_nxt = y_temp;
								for(i=0;i<7;i=i+1) begin
									for(j=0;j<9;j=j+1) begin
										if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
										else blood_minus[i][j] = 0;
									end
								end
							end
							else begin
								x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
								x_pre_nxt = x_temp;
								y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
								y_pre_nxt = y_temp;
								for(i=0;i<7;i=i+1) begin
									for(j=0;j<9;j=j+1) begin
										if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
										else blood_minus[i][j] = 0;
									end
								end
							end
						end
						endcase
					end
					TRI1: begin
						case(types[x_index_right][y_index_down])
						SQU: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end		
						end
						TRI1: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI2: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						default: begin
							if($signed(y) - $signed(y_pre) > $signed(x) - $signed(x_pre)) begin
								x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
								x_pre_nxt = x_temp;
								y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
								y_pre_nxt = y_temp;
								for(i=0;i<7;i=i+1) begin
									for(j=0;j<9;j=j+1) begin
										if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
										else blood_minus[i][j] = 0;
									end
								end
							end
							else begin
							end
						end
						endcase
					end
					TRI2: begin
						case(types[x_index_right][y_index_down])
						SQU: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end		
						end
						TRI1: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI2: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						default: begin
							if($signed(y) - $signed(y_pre) > $signed(x) - $signed(x_pre)) begin
								x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
								x_pre_nxt = x_temp;
								y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
								y_pre_nxt = y_temp;
								for(i=0;i<7;i=i+1) begin
									for(j=0;j<9;j=j+1) begin
										if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
										else blood_minus[i][j] = 0;
									end
								end
							end
							else begin
							end
						end
						endcase
					end
					TRI4: begin
						if($signed(y) - $signed(y_pre) > $signed(x) - $signed(x_pre)) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
					end
					default: begin
						case(types[x_index_right][y_index_down])
						SQU: begin
							if($signed(y) - $signed(y_pre) > $signed(x) - $signed(x_pre)) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						end
						TRI1: begin
							if($signed(y) - $signed(y_pre) > $signed(x) - $signed(x_pre)) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						end
						TRI2: begin
							if($signed(y) - $signed(y_pre) > $signed(x) - $signed(x_pre)) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						end
						TRI3: begin
							if($signed(y) - $signed(y_pre) > $signed(x) - $signed(x_pre)) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						end
						default: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									blood_minus[i][j] = 0;
								end
							end
						end
						endcase
					end
					endcase
				end
				else if(blood[x_index_right][y_index_up] !=0 && blood[x_index_right][y_index_down] != 0) begin
					case(types[x_index_right][y_index_up])
					SQU: begin
						case(types[x_index_right][y_index_down])
						SQU: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end		
						end
						TRI2: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI3: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						default: begin
							if($signed(y_temp) >= $signed(x_temp) + 11) begin
								x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
								x_pre_nxt = x_temp;
								y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
								y_pre_nxt = y_temp;
								for(i=0;i<7;i=i+1) begin
									for(j=0;j<9;j=j+1) begin
										if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
										else blood_minus[i][j] = 0;
									end
								end
							end
							else begin
								x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
								x_pre_nxt = x_temp;
								y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
								y_pre_nxt = y_temp;
								for(i=0;i<7;i=i+1) begin
									for(j=0;j<9;j=j+1) begin
										if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
										else blood_minus[i][j] = 0;
									end
								end
							end
						end
						endcase
					end
					TRI2: begin
						case(types[x_index_right][y_index_down])
						SQU: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end		
						end
						TRI2: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI3: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						default: begin
							if($signed(y_temp) >= $signed(x_temp) + 11) begin
								x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
								x_pre_nxt = x_temp;
								y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
								y_pre_nxt = y_temp;
								for(i=0;i<7;i=i+1) begin
									for(j=0;j<9;j=j+1) begin
										if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
										else blood_minus[i][j] = 0;
									end
								end
							end
							else begin
								x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
								x_pre_nxt = x_temp;
								y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
								y_pre_nxt = y_temp;
								for(i=0;i<7;i=i+1) begin
									for(j=0;j<9;j=j+1) begin
										if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
										else blood_minus[i][j] = 0;
									end
								end
							end
						end
						endcase
					end
					TRI3: begin
						case(types[x_index_right][y_index_down])
						SQU: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end		
						end
						TRI2: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI3: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						default: begin
							if($signed(y_temp) >= $signed(x_temp) + 11) begin
								x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
								x_pre_nxt = x_temp;
								y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
								y_pre_nxt = y_temp;
								for(i=0;i<7;i=i+1) begin
									for(j=0;j<9;j=j+1) begin
										if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
										else blood_minus[i][j] = 0;
									end
								end
							end
							else begin
								x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
								x_pre_nxt = x_temp;
								y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
								y_pre_nxt = y_temp;
								for(i=0;i<7;i=i+1) begin
									for(j=0;j<9;j=j+1) begin
										if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
										else blood_minus[i][j] = 0;
									end
								end
							end
						end
						endcase
					end
					TRI4: begin
						if($signed(y) - $signed(y_pre) > $signed(x) - $signed(x_pre)) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
					end
					default: begin
						case(types[x_index_right][y_index_down])
						SQU: begin
							if($signed(y_temp) >= $signed(x_temp) + 11) begin
								x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
								x_pre_nxt = x_temp;
								y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
								y_pre_nxt = y_temp;
								for(i=0;i<7;i=i+1) begin
									for(j=0;j<9;j=j+1) begin
										if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
										else blood_minus[i][j] = 0;
									end
								end
							end
							else begin
								x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
								x_pre_nxt = x_temp;
								y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
								y_pre_nxt = y_temp;
								for(i=0;i<7;i=i+1) begin
									for(j=0;j<9;j=j+1) begin
										if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
										else blood_minus[i][j] = 0;
									end
								end
							end
						end
						TRI1: begin
							if($signed(y_temp) >= $signed(x_temp) + 11) begin
								x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
								x_pre_nxt = x_temp;
								y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
								y_pre_nxt = y_temp;
								for(i=0;i<7;i=i+1) begin
									for(j=0;j<9;j=j+1) begin
										if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
										else blood_minus[i][j] = 0;
									end
								end
							end
							else begin
								x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
								x_pre_nxt = x_temp;
								y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
								y_pre_nxt = y_temp;
								for(i=0;i<7;i=i+1) begin
									for(j=0;j<9;j=j+1) begin
										if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
										else blood_minus[i][j] = 0;
									end
								end
							end
						end
						TRI2: begin
							if($signed(y_temp) >= $signed(x_temp) + 11) begin
								x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
								x_pre_nxt = x_temp;
								y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
								y_pre_nxt = y_temp;
								for(i=0;i<7;i=i+1) begin
									for(j=0;j<9;j=j+1) begin
										if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
										else blood_minus[i][j] = 0;
									end
								end
							end
							else begin
								x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
								x_pre_nxt = x_temp;
								y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
								y_pre_nxt = y_temp;
								for(i=0;i<7;i=i+1) begin
									for(j=0;j<9;j=j+1) begin
										if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
										else blood_minus[i][j] = 0;
									end
								end
							end
						end
						TRI3: begin
							if($signed(y_temp) >= $signed(x_temp) + 11) begin
								x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
								x_pre_nxt = x_temp;
								y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
								y_pre_nxt = y_temp;
								for(i=0;i<7;i=i+1) begin
									for(j=0;j<9;j=j+1) begin
										if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
										else blood_minus[i][j] = 0;
									end
								end
							end
							else begin
								x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
								x_pre_nxt = x_temp;
								y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
								y_pre_nxt = y_temp;
								for(i=0;i<7;i=i+1) begin
									for(j=0;j<9;j=j+1) begin
										if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
										else blood_minus[i][j] = 0;
									end
								end
							end
						end
						default: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									blood_minus[i][j] = 0;
								end
							end
						end
						endcase
					end
					endcase
				end
				else if(blood[x_index_left][y_index_down] !=0) begin
					case(types[x_index_left][y_index_down])
					SQU: begin
						if($signed(y_temp) >= $signed(x_temp) + 11) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
					end
					TRI1: begin	
						if($signed(y_temp) >= $signed(x_temp) + 11) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
					end	
					TRI2: begin	
						if($signed(y_temp) >= $signed(x_temp) + 11) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
					end	
					TRI4: begin	
						if($signed(y_temp) >= $signed(x_temp) + 11) begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
					end		
					default: begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end
					end
					endcase
				end
				else if(blood[x_index_right][y_index_up] != 0) begin
					case(types[x_index_right][y_index_up])
					SQU: begin
						if($signed(y_temp) >= $signed(x_temp) + 11) begin
							x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
					end
					TRI2: begin
						if($signed(y_temp) >= $signed(x_temp) + 11) begin
							x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end	
					end	
					TRI3: begin	
						if($signed(y_temp) >= $signed(x_temp) + 11) begin
							x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
					end	
					TRI4: begin	
						if($signed(y_temp) >= $signed(x_temp) + 11) begin
							x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						else begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
					end		
					default: begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end
					end
					endcase
				end
				else if(blood[x_index_right][y_index_down] != 0) begin
					case(types[x_index_right][y_index_down])
					SQU: begin
						x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					TRI1: begin
						x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					TRI2: begin
						x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					TRI3: begin
						x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					default: begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end
					end
					endcase
				end
				else begin
					x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end
				end
			end
			else if(x < x_pre && y <= y_pre) begin
				if(blood[x_index_left][y_index_up] !=0 && blood[x_index_left][y_index_down] != 0) begin
					case(types[x_index_left][y_index_down])
					SQU: begin
						case(types[x_index_left][y_index_up])
						SQU: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI1: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI4: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						default: begin
							x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						endcase
					end
					TRI1: begin
						case(types[x_index_left][y_index_up])
						SQU: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI1: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI4: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						default: begin
							x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						endcase
					end
					TRI2: begin
						x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
					end
					TRI4: begin
						case(types[x_index_left][y_index_up])
						SQU: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI1: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI4: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						default: begin
							x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						endcase
					end
					default: begin
						case(types[x_index_left][y_index_up])
						SQU: begin
							x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI1: begin
							x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI3: begin
							x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI4: begin
							x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						default: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									blood_minus[i][j] = 0;
								end
							end
						end
						endcase
					end
					endcase
				end
				else if(blood[x_index_right][y_index_up] !=0 && blood[x_index_left][y_index_up] != 0) begin
					case(types[x_index_right][y_index_up])
					SQU: begin
						case(types[x_index_left][y_index_up])
						SQU: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI3: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI4: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						default: begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						endcase
					end
					TRI2: begin
						x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					TRI3: begin
						case(types[x_index_left][y_index_up])
						SQU: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI3: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI4: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						default: begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						endcase
					end
					TRI4: begin
						case(types[x_index_left][y_index_up])
						SQU: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI3: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI4: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						default: begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						endcase
					end
					default: begin
						case(types[x_index_left][y_index_up])
						SQU: begin
							x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI1: begin
							x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI3: begin
							x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI4: begin
							x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						default: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									blood_minus[i][j] = 0;
								end
							end
						end
						endcase
					end
					endcase
				end
				else if(blood[x_index_left][y_index_down] !=0) begin
					case(types[x_index_left][y_index_down])
					SQU: begin
						x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					TRI1: begin
						x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					TRI2: begin
						x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					TRI4: begin
						x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					default: begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end
					end
					endcase
				end
				else if(blood[x_index_right][y_index_up] != 0) begin
					case(types[x_index_right][y_index_up])
					SQU: begin
						x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					TRI2: begin
						x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					TRI3: begin
						x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					TRI4: begin
						x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_right && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					default: begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end
					end
					endcase
				end
				else if(blood[x_index_left][y_index_up] != 0) begin
					case(types[x_index_left][y_index_up])
					SQU: begin
						x_nxt = $signed(x_temp) + $signed(y_ore) - $signed(y);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					TRI1: begin
						x_nxt = $signed(x_temp) + $signed(y_ore) - $signed(y);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					TRI3: begin
						x_nxt = $signed(x_temp) + $signed(y_ore) - $signed(y);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					TRI4: begin
						x_nxt = $signed(x_temp) + $signed(y_ore) - $signed(y);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					default: begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end
					end
					endcase
				end
				else begin
					x_nxt = x_temp;
					x_pre_nxt = x;
					y_nxt = y_temp;
					y_pre_nxt = y;
					for(i=0;i<7;i=i+1) begin
						for(j=0;j<9;j=j+1) begin
							blood_minus[i][j] = 0;
						end
					end
				end
			end
			else begin
				if(blood[x_index_left][y_index_down] !=0 && blood[x_index_right][y_index_down] != 0) begin
					case(types[x_index_right][y_index_down]) 
					SQU: begin
						case(types[x_index_left][y_index_down])
						SQU: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI1: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI2: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						default: begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						endcase
					end
					TRI1: begin
						case(types[x_index_left][y_index_down])
						SQU: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI1: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI2: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						default: begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	

						end
						endcase
					end
					TRI2: begin
						case(types[x_index_left][y_index_down])
						SQU: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI1: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI2: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_pre;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						default: begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	

						end
						endcase
					end
					TRI3: begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_pre;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					default: begin
						case(types[x_index_left][y_index_down])
						SQU: begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI1: begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI2: begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI4: begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						default: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						endcase
					end
					endcase
				end
				else if(blood[x_index_left][y_index_up] !=0 && blood[x_index_left][y_index_down] != 0) begin
					case(types[x_index_left][y_index_up]) 
					SQU: begin
						case(types[x_index_left][y_index_down])
						SQU: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI1: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI4: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						default: begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						endcase
					end
					TRI1: begin
						case(types[x_index_left][y_index_down])
						SQU: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI1: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI4: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						default: begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						endcase
					end
					TRI3: begin
						x_nxt = x_pre;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					TRI4: begin
						case(types[x_index_left][y_index_down])
						SQU: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI1: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI4: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						default: begin
							x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
							x_pre_nxt = x_temp;
							y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
							y_pre_nxt = y_temp;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						endcase
					end
					default: begin
						case(types[x_index_left][y_index_down])
						SQU: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end	
						end
						TRI1: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI2: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						TRI4: begin
							x_nxt = x_pre;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						default: begin
							x_nxt = x_temp;
							x_pre_nxt = x;
							y_nxt = y_temp;
							y_pre_nxt = y;
							for(i=0;i<7;i=i+1) begin
								for(j=0;j<9;j=j+1) begin
									if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
									else blood_minus[i][j] = 0;
								end
							end
						end
						endcase
					end
					endcase
				end
				else if(blood[x_index_left][y_index_up] !=0) begin
					case(types[x_index_left][y_index_up])
					SQU: begin
						x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					TRI1: begin
						x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					TRI3: begin
						x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					TRI4: begin
						x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_up) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					default: begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end
					endcase
				end
				else if(blood[x_index_right][y_index_down] != 0) begin
					case(types[x_index_right][y_index_down])
					SQU: begin
						x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					TRI1: begin
						x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					TRI2: begin
						x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					TRI3: begin
						x_nxt = $signed(x_temp) + $signed(y) - $signed(y_pre);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x) - $signed(x_pre);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_right && j==y_index_down) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					default: begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end
					endcase
				end
				else if(blood[x_index_left][y_index_down] != 0) begin
					case(types[x_index_left][y_index_down])
					SQU: begin
						x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					TRI1: begin
						x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					TRI2: begin
						x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end
					end
					TRI4: begin
						x_nxt = $signed(x_temp) + $signed(y_pre) - $signed(y);
						x_pre_nxt = x_temp;
						y_nxt = $signed(y_temp) + $signed(x_pre) - $signed(x);
						y_pre_nxt = y_temp;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								if(i==x_index_left && j==y_index_down) blood_minus[i][j] = 1;
								else blood_minus[i][j] = 0;
							end
						end	
					end
					default: begin
						x_nxt = x_temp;
						x_pre_nxt = x;
						y_nxt = y_temp;
						y_pre_nxt = y;
						for(i=0;i<7;i=i+1) begin
							for(j=0;j<9;j=j+1) begin
								blood_minus[i][j] = 0;
							end
						end	
					end
					endcase
				end
				else begin
					x_nxt = x_temp;
					x_pre_nxt = x;
					y_nxt = y_temp;
					y_pre_nxt = y;
					for(i=0;i<7;i=i+1) begin
						for(j=0;j<9;j=j+1) begin
							blood_minus[i][j] = 0;
						end
					end	
				end
			end
		end
	end
end
		
endmodule