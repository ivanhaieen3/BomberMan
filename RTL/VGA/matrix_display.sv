module matrix_display (
	input logic clk,
	input logic resetN,
	input logic [10:0] offsetX,
	input logic [10:0] offsetY,
	input logic InsideRectangle,
	input logic [10:0] Bomb_offsetX,
	input logic [10:0] Bomb_offsetY,
	input logic explosion,
	input logic [1:0] random_explosion,
	input logic [10:0] bomber_TLX,
	input logic [10:0] bomber_TLY,
	input logic collison_bomber_mine,
	input logic bomb,



   output logic grassDrawReq,	
	output logic stoneWallDrawReq,
	output logic wallChange1DrawReq,
	output logic wallChange2DrawReq,
	output logic EXPLOSIONDrawReq,
   output logic mineDrawReq,


	output logic [7:0] RGBout, 
	output logic [3:0] HitEdgeCode,
	output logic [4:0] walls_destroyed_out


);

localparam  logic	[3:0] stone       = 4'b0100;
localparam  logic	[3:0] newstone    = 4'b0100;

localparam  logic	[3:0] GRASS       = 4'b0000;
localparam  logic	[3:0] EMPTY       = 4'hFF;
localparam  logic	[3:0] wallChange1 = 4'b0010;
localparam  logic	[3:0] wallChange2 = 4'b0001;
localparam  logic	[3:0] EXPLOSION   = 4'b0111;
localparam  logic	[3:0] mine        = 4'b0101;





localparam logic [7:0] TRANSPARENT_ENCODING = 8'hFF;
logic [4:0] walls_destroyed;


logic [4:0] x_idx;
logic [3:0] y_idx;
logic[0:15][0:19][3:0] MazeBiMapMask;

logic explosionActive;

logic [4:0] x_idx1;
logic [3:0] y_idx1;

logic	flag ;


assign walls_destroyed_out = walls_destroyed;
always_ff@(posedge clk or negedge resetN)
begin
	if(!resetN) begin
		explosionActive <= 1'b0;
		walls_destroyed = 5'b0;
      x_idx <= 1024;
		y_idx <= 1024;
		

 MazeBiMapMask =
{
  {EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY,  EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY},
  {EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY,  EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY},
  {newstone, newstone, newstone, newstone, newstone, newstone, newstone, newstone, newstone, newstone,newstone, newstone, newstone, newstone, newstone, newstone, newstone, newstone, newstone, newstone},
  {newstone, GRASS, GRASS, GRASS, wallChange1, GRASS, GRASS, GRASS, GRASS, GRASS,mine, GRASS, GRASS, GRASS, GRASS, wallChange1, GRASS, GRASS, GRASS, newstone},
  {newstone, stone, wallChange1, stone, GRASS, stone, GRASS, stone, GRASS, stone,wallChange1, stone, wallChange1, stone, GRASS, stone, wallChange1, stone, GRASS, newstone},
  {newstone, GRASS, GRASS, GRASS, GRASS, GRASS, mine, wallChange1, GRASS, GRASS,wallChange1, GRASS, GRASS, GRASS, GRASS, GRASS, GRASS, GRASS, GRASS, newstone},
  {newstone, stone, GRASS, stone, wallChange1, stone, wallChange1, stone, wallChange1, stone,GRASS, stone, GRASS, stone, wallChange1, stone, GRASS, stone, GRASS, newstone},
  {newstone, GRASS, wallChange1, GRASS, GRASS, GRASS, GRASS, GRASS, GRASS, GRASS,GRASS, GRASS, GRASS, GRASS, GRASS, GRASS, GRASS, GRASS, mine, newstone},
  {newstone, stone, GRASS, stone, wallChange1, stone, wallChange1, stone, wallChange1, stone,GRASS, stone, wallChange1, stone, GRASS, stone, GRASS, stone, GRASS, newstone},
  {newstone, GRASS, wallChange1, GRASS, GRASS, GRASS, GRASS, GRASS, GRASS, GRASS,GRASS, GRASS, GRASS, GRASS, GRASS, GRASS, GRASS, GRASS, GRASS, newstone},
  {newstone, stone, GRASS, stone, GRASS, stone, wallChange1, stone, GRASS, stone,GRASS, stone, GRASS, stone, GRASS, stone, wallChange1, stone, GRASS, newstone},
  {newstone, GRASS, GRASS, GRASS, mine, GRASS, GRASS, GRASS, GRASS, GRASS,GRASS, mine, GRASS, mine, GRASS, GRASS, GRASS, GRASS, GRASS, newstone},
  {newstone, stone, wallChange1, stone, GRASS, stone, GRASS, stone, wallChange1, stone,GRASS, stone, GRASS, stone, wallChange1, stone, GRASS, stone, GRASS, newstone},
  {newstone, GRASS, GRASS, GRASS, wallChange1, GRASS, GRASS, GRASS, GRASS, GRASS,GRASS, wallChange1, GRASS, GRASS, GRASS, GRASS, GRASS, GRASS, GRASS, newstone},

  {newstone, newstone, newstone, newstone, newstone, newstone, newstone, newstone, newstone, newstone,newstone, newstone, newstone, newstone, newstone, newstone, newstone, newstone, newstone, newstone},
  {stone, stone, stone, stone, stone, stone, stone, stone, stone, stone,stone, stone, stone, stone, stone, stone, stone, stone, stone, stone}
};
	end
	   else begin 
				x_idx <= (Bomb_offsetX+16 >> 5);
            y_idx <= (Bomb_offsetY+16 >> 5);
							flag =1'b0;
       		if (collison_bomber_mine)
         begin 
			if (MazeBiMapMask[y_idx][x_idx] == mine)begin
			MazeBiMapMask[y_idx][x_idx] <= EXPLOSION;
			flag =1'b1;
			 end
			end
		
	  if (explosion && !explosionActive && (flag || bomb)) begin
				explosionActive <= 1'b1;
           
				case (MazeBiMapMask[y_idx][x_idx]) 
							wallChange2:
						       	MazeBiMapMask[y_idx][x_idx] <= GRASS;
                     wallChange1:
						      	MazeBiMapMask[y_idx][x_idx] <= wallChange2;
                     default: 
								if (MazeBiMapMask[y_idx][x_idx] < stone) begin
									MazeBiMapMask[y_idx][x_idx] <= EXPLOSION;
								end //if
            endcase
				if(random_explosion) begin
				
					if (x_idx - 1 >= 0 && MazeBiMapMask[y_idx][x_idx - 1] != stone) begin
					// Update the cell to the left of the explosion
						
							case (MazeBiMapMask[y_idx][x_idx - 1]) 
										wallChange2: begin 
												MazeBiMapMask[y_idx][x_idx - 1] <= GRASS;
												walls_destroyed  = walls_destroyed +5'b1; 
										end
										 wallChange1: begin 
												MazeBiMapMask[y_idx][x_idx - 1] <= wallChange2;
												walls_destroyed  = walls_destroyed +5'b1; 
										end
										 default: 
											  if (MazeBiMapMask[y_idx][x_idx - 1] < stone) begin
													MazeBiMapMask[y_idx][x_idx - 1] <= EXPLOSION;
												end //if
							 endcase
					end //left direction
					
					if (x_idx + 1 < 20 && MazeBiMapMask[y_idx][x_idx + 1] != stone ) begin
							 case (MazeBiMapMask[y_idx][x_idx + 1]) 
								  wallChange2: begin 
										MazeBiMapMask[y_idx][x_idx + 1] <= GRASS;
										walls_destroyed  = walls_destroyed +5'b1; 
								  end
								  wallChange1: begin 
										MazeBiMapMask[y_idx][x_idx + 1] <= wallChange2;
										walls_destroyed  = walls_destroyed +5'b1; 
								  end
								  default: 
										if (MazeBiMapMask[y_idx][x_idx + 1] < stone) begin
											 MazeBiMapMask[y_idx][x_idx + 1] <= EXPLOSION;
										end //if
							 endcase
						end //right direction
						
				end //random_explosion(horizon) 
				
				if(!random_explosion) begin 
				
					if (y_idx - 1 >= 0 && MazeBiMapMask[y_idx - 1][x_idx] != stone) begin
							 case (MazeBiMapMask[y_idx - 1][x_idx]) 
								  wallChange2: begin 
										MazeBiMapMask[y_idx - 1][x_idx] <= GRASS;
										walls_destroyed  = walls_destroyed +5'b1; 
								  end
								  wallChange1: begin 
										MazeBiMapMask[y_idx - 1][x_idx] <= wallChange2;
										walls_destroyed  = walls_destroyed +5'b1; 
								  end
								  default: 
										if (MazeBiMapMask[y_idx - 1][x_idx] < stone) begin
											 MazeBiMapMask[y_idx - 1][x_idx] <= EXPLOSION;
										end //if
							 endcase
						end //up direction 
				
					if (y_idx + 1 < 16 && MazeBiMapMask[y_idx + 1][x_idx] != stone ) begin
							 case (MazeBiMapMask[y_idx + 1][x_idx]) 
								  wallChange2: begin 
										MazeBiMapMask[y_idx + 1][x_idx] <= GRASS;
										walls_destroyed  = walls_destroyed +5'b1; 
								  end
								  wallChange1: begin 
										MazeBiMapMask[y_idx + 1][x_idx] <= wallChange2;
										walls_destroyed  = walls_destroyed +5'b1; 
								  end
								  default: 
										if (MazeBiMapMask[y_idx + 1][x_idx] < stone) begin
											 MazeBiMapMask[y_idx + 1][x_idx] <= EXPLOSION;
										end //if
							 endcase
					end // down direction
				end  //random_explosion(vertical)
			end // if explosion
				
        if (!explosion) begin
					
					
					if (MazeBiMapMask[y_idx][x_idx] == EXPLOSION) begin
							MazeBiMapMask[y_idx][x_idx] <= GRASS;
					end 

					if (x_idx - 1 >= 0 && MazeBiMapMask[y_idx][x_idx - 1] == EXPLOSION) begin
							MazeBiMapMask[y_idx][x_idx - 1] <= GRASS;
					end 
					if (x_idx + 1 < 20 && MazeBiMapMask[y_idx][x_idx + 1] == EXPLOSION) begin
							MazeBiMapMask[y_idx][x_idx + 1] <= GRASS;
					end
					if (y_idx - 1 >= 0 && MazeBiMapMask[y_idx - 1][x_idx] == EXPLOSION) begin
							MazeBiMapMask[y_idx - 1][x_idx] <= GRASS;
					end 
					if (y_idx + 1 < 16  && MazeBiMapMask[y_idx + 1][x_idx] == EXPLOSION) begin
							MazeBiMapMask[y_idx + 1][x_idx] <= GRASS;
					end
					explosionActive <= 1'b0;
					flag =1'b0;
        end // if !explosion
    end
end

logic[0:31][0:31][7:0] stone_colors = {
{8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00},
{8'h8c, 8'hb0, 8'hb1, 8'hb1, 8'hb1, 8'hb1, 8'hb1, 8'had, 8'h8c, 8'h8c, 8'had, 8'hb1, 8'hb1, 8'hb1, 8'had, 8'h8d, 8'h6d, 8'h49, 8'h49, 8'h48, 8'h48, 8'h48, 8'h6d, 8'h6d, 8'h68, 8'h68, 8'h8d, 8'h8d, 8'h8d, 8'h8d, 8'h68, 8'h68},
{8'hb0, 8'hb1, 8'hd6, 8'hda, 8'hda, 8'hda, 8'hd6, 8'hb2, 8'h91, 8'h8d, 8'hb2, 8'hd6, 8'hda, 8'hd6, 8'hb6, 8'hb2, 8'hb6, 8'hb6, 8'h92, 8'h91, 8'h6d, 8'h6d, 8'hb6, 8'hb6, 8'h8d, 8'h91, 8'hb6, 8'hd6, 8'hd6, 8'hb2, 8'h6d, 8'h68},
{8'hb1, 8'hd6, 8'hdb, 8'hdb, 8'hdb, 8'hb6, 8'hb6, 8'hb6, 8'h92, 8'h6d, 8'hb6, 8'hff, 8'hdb, 8'hdb, 8'hdb, 8'hdb, 8'hdb, 8'hdb, 8'hdb, 8'hb6, 8'h92, 8'h92, 8'hdb, 8'hdb, 8'hb6, 8'hb6, 8'hdb, 8'hdb, 8'hdb, 8'hb6, 8'h6d, 8'h69},
{8'hb1, 8'hd6, 8'hdb, 8'hdb, 8'hb6, 8'h92, 8'hb6, 8'hb6, 8'h92, 8'h6d, 8'hb6, 8'hff, 8'hdb, 8'hdb, 8'hdb, 8'hdb, 8'hff, 8'hdb, 8'hdb, 8'hb6, 8'h92, 8'h92, 8'hdb, 8'hdb, 8'hb6, 8'hb6, 8'hb6, 8'hdb, 8'hdb, 8'hb6, 8'h6d, 8'h69},
{8'h8c, 8'hb1, 8'h92, 8'h92, 8'h92, 8'hb6, 8'hb6, 8'hb6, 8'hb6, 8'h92, 8'hb6, 8'hdb, 8'hdb, 8'hdb, 8'hdb, 8'hb6, 8'hb6, 8'hdb, 8'hdb, 8'hb6, 8'h92, 8'h92, 8'hdb, 8'hdb, 8'hb6, 8'hb6, 8'h92, 8'h92, 8'h92, 8'h6d, 8'h6d, 8'h48},
{8'h68, 8'h48, 8'h49, 8'h49, 8'h6d, 8'hdb, 8'hdb, 8'hb6, 8'hb6, 8'hb6, 8'hb6, 8'hb6, 8'hdb, 8'hdb, 8'hb6, 8'h6d, 8'h6d, 8'h92, 8'hb6, 8'hdb, 8'hdb, 8'hb6, 8'hb6, 8'hb6, 8'hb6, 8'h92, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h44},
{8'h8c, 8'h8d, 8'h6d, 8'h6d, 8'h92, 8'hb6, 8'hb2, 8'hcd, 8'hcd, 8'hcd, 8'hcd, 8'hcd, 8'hb2, 8'h92, 8'h92, 8'h6d, 8'h6d, 8'h6d, 8'h92, 8'hb2, 8'hcd, 8'hcd, 8'hcd, 8'hcd, 8'hcd, 8'had, 8'h8d, 8'h6d, 8'h6d, 8'h6d, 8'h49, 8'h48},
{8'hb1, 8'hda, 8'hdb, 8'hb6, 8'h92, 8'h49, 8'h84, 8'he0, 8'he0, 8'he0, 8'he0, 8'he0, 8'h84, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h64, 8'hc0, 8'he0, 8'he0, 8'he0, 8'he0, 8'he9, 8'hd2, 8'hdb, 8'hdb, 8'hb6, 8'h6d, 8'h69},
{8'hb1, 8'hda, 8'hdb, 8'hb6, 8'hb2, 8'h84, 8'ha4, 8'he8, 8'he8, 8'he8, 8'he8, 8'he8, 8'ha4, 8'h64, 8'h48, 8'h28, 8'h28, 8'h28, 8'h44, 8'h84, 8'he8, 8'he8, 8'he8, 8'he8, 8'he8, 8'hec, 8'hcd, 8'hd2, 8'hfb, 8'hb6, 8'h6d, 8'h69},
{8'hb1, 8'hda, 8'hdb, 8'hb6, 8'hcd, 8'he0, 8'he8, 8'hfc, 8'hfc, 8'hfc, 8'hfc, 8'hfc, 8'hec, 8'hc0, 8'h68, 8'h0c, 8'h0c, 8'h2c, 8'h84, 8'he4, 8'hf4, 8'hfc, 8'hfc, 8'hfc, 8'hfc, 8'hf0, 8'he4, 8'he9, 8'hf6, 8'hb6, 8'h6d, 8'h69},
{8'hb1, 8'hda, 8'hdb, 8'hb6, 8'hcd, 8'he0, 8'he8, 8'hfc, 8'hd8, 8'hb4, 8'hd8, 8'hfc, 8'hec, 8'hc0, 8'h68, 8'h10, 8'h10, 8'h2c, 8'h88, 8'he4, 8'hf4, 8'hfc, 8'hb4, 8'hb4, 8'hf8, 8'hf0, 8'he4, 8'he9, 8'hd2, 8'hb6, 8'h6d, 8'h69},
{8'hb1, 8'hda, 8'hdb, 8'hb6, 8'hcd, 8'he0, 8'he8, 8'hfc, 8'h6c, 8'h00, 8'h90, 8'hfc, 8'hec, 8'hc4, 8'h6c, 8'h18, 8'h18, 8'h34, 8'h88, 8'he4, 8'hf4, 8'hd8, 8'h24, 8'h24, 8'hb4, 8'hf0, 8'he4, 8'he9, 8'hd2, 8'h92, 8'h6d, 8'h69},
{8'hb1, 8'hda, 8'hdb, 8'h92, 8'ha9, 8'he0, 8'he8, 8'hfc, 8'hd4, 8'h90, 8'hd8, 8'hfc, 8'hec, 8'hc4, 8'h6c, 8'h18, 8'h18, 8'h34, 8'h88, 8'he4, 8'hf4, 8'hfc, 8'hb4, 8'hb0, 8'hf8, 8'hf0, 8'he4, 8'he9, 8'hd2, 8'h92, 8'h6d, 8'h69},
{8'hb1, 8'hda, 8'hb6, 8'h92, 8'ha9, 8'he0, 8'he8, 8'hfc, 8'hfc, 8'hfc, 8'hfc, 8'hfc, 8'hec, 8'hc4, 8'h6c, 8'h18, 8'h18, 8'h34, 8'h88, 8'he4, 8'hf4, 8'hfc, 8'hfc, 8'hfc, 8'hfc, 8'hf0, 8'he4, 8'he9, 8'hd2, 8'h92, 8'h6d, 8'h69},
{8'ha8, 8'hcd, 8'hc9, 8'ha4, 8'hc4, 8'he0, 8'he4, 8'hec, 8'hec, 8'hec, 8'hec, 8'hec, 8'ha8, 8'h48, 8'h30, 8'h18, 8'h18, 8'h14, 8'h30, 8'h88, 8'hcc, 8'hec, 8'hec, 8'hec, 8'hec, 8'he8, 8'he0, 8'hc0, 8'hc4, 8'ha9, 8'ha4, 8'h84},
{8'ha4, 8'hc0, 8'hc0, 8'hc0, 8'hc0, 8'hc0, 8'he0, 8'he0, 8'he0, 8'he0, 8'he0, 8'he0, 8'h68, 8'h10, 8'h14, 8'h18, 8'h18, 8'h14, 8'h10, 8'h2c, 8'ha0, 8'he0, 8'he0, 8'he0, 8'he0, 8'he0, 8'he0, 8'hc0, 8'hc0, 8'hc0, 8'hc0, 8'h80},
{8'h84, 8'ha0, 8'hc4, 8'hf0, 8'hf0, 8'hf0, 8'he8, 8'he0, 8'he0, 8'he0, 8'he0, 8'he0, 8'ha0, 8'h64, 8'h68, 8'h68, 8'h68, 8'h68, 8'h68, 8'h84, 8'hc0, 8'he0, 8'he0, 8'he0, 8'he0, 8'he4, 8'hec, 8'hf0, 8'hf0, 8'he8, 8'hc0, 8'ha0},
{8'h80, 8'ha0, 8'he8, 8'hfc, 8'hfc, 8'hfc, 8'hf0, 8'hc0, 8'hc0, 8'hc0, 8'hc0, 8'hc0, 8'hc0, 8'hc0, 8'hc0, 8'hc0, 8'hc0, 8'hc0, 8'hc0, 8'hc0, 8'hc0, 8'hc0, 8'hc0, 8'hc0, 8'hc0, 8'he8, 8'hf4, 8'hfc, 8'hfc, 8'hf0, 8'hc0, 8'ha0},
{8'h80, 8'ha0, 8'ha4, 8'h90, 8'hb4, 8'hfc, 8'hd4, 8'h84, 8'ha8, 8'hf0, 8'hf0, 8'hf0, 8'ha8, 8'h84, 8'ha8, 8'hf0, 8'hf0, 8'hcc, 8'ha8, 8'h84, 8'hcc, 8'hf0, 8'hf0, 8'hcc, 8'h84, 8'hac, 8'hd8, 8'hf8, 8'hf0, 8'he8, 8'hc0, 8'ha0},
{8'h84, 8'ha4, 8'ha4, 8'h64, 8'h8c, 8'hf4, 8'hb0, 8'h48, 8'hb4, 8'hfc, 8'hfc, 8'hfc, 8'h90, 8'h6c, 8'hb4, 8'hfc, 8'hfc, 8'hd8, 8'h90, 8'h6c, 8'hd8, 8'hfc, 8'hfc, 8'hd8, 8'h6c, 8'h8c, 8'hd4, 8'hec, 8'hc4, 8'hc0, 8'hc0, 8'ha0},
{8'h88, 8'hcd, 8'hc9, 8'h84, 8'ha4, 8'hec, 8'ha8, 8'h48, 8'hb4, 8'hfc, 8'hfc, 8'hfc, 8'h90, 8'h6c, 8'hb4, 8'hfc, 8'hfc, 8'hd8, 8'h90, 8'h6c, 8'hd8, 8'hfc, 8'hfc, 8'hd8, 8'h6c, 8'h88, 8'hac, 8'he8, 8'hc0, 8'hc0, 8'ha9, 8'h84},
{8'h8d, 8'hd6, 8'hd2, 8'hc4, 8'hc4, 8'hc4, 8'ha4, 8'h64, 8'hb0, 8'hf4, 8'hf8, 8'hf8, 8'hac, 8'h68, 8'hb0, 8'hf8, 8'hf8, 8'hd4, 8'hac, 8'h68, 8'hd4, 8'hf8, 8'hf8, 8'hd4, 8'h88, 8'h84, 8'ha4, 8'hc4, 8'hc4, 8'ha9, 8'h6d, 8'h69},
{8'h8d, 8'hd6, 8'hd6, 8'hcd, 8'hcd, 8'hcd, 8'ha9, 8'h84, 8'hc8, 8'hec, 8'hec, 8'hec, 8'ha4, 8'ha4, 8'hc8, 8'hec, 8'hec, 8'hc8, 8'ha4, 8'ha4, 8'hc8, 8'hec, 8'hec, 8'hc8, 8'ha4, 8'ha9, 8'hcd, 8'hcd, 8'hcd, 8'had, 8'h6d, 8'h69},
{8'h8d, 8'hb6, 8'hdb, 8'hdb, 8'hb6, 8'hb6, 8'had, 8'hc4, 8'hc4, 8'hc4, 8'hc4, 8'hc4, 8'hc4, 8'hc4, 8'hc4, 8'hc4, 8'hc4, 8'hc4, 8'hc4, 8'hc4, 8'hc4, 8'hc4, 8'hc4, 8'hc4, 8'hc4, 8'hcd, 8'hd6, 8'hdb, 8'hb6, 8'h92, 8'h6d, 8'h69},
{8'h8d, 8'hb6, 8'hdb, 8'hdb, 8'hdb, 8'hb6, 8'hb2, 8'hcd, 8'hcd, 8'hcd, 8'hcd, 8'hcd, 8'hcd, 8'hcd, 8'hcd, 8'hcd, 8'hcd, 8'hcd, 8'hcd, 8'hcd, 8'hcd, 8'hcd, 8'hcd, 8'hcd, 8'hcd, 8'hd2, 8'hd6, 8'hb6, 8'hb6, 8'h6d, 8'h49, 8'h48},
{8'h68, 8'h91, 8'hb6, 8'hdb, 8'hdb, 8'hb6, 8'hb6, 8'hb6, 8'hb6, 8'hb6, 8'hb6, 8'hb6, 8'hb6, 8'hb6, 8'hb6, 8'hb6, 8'hb6, 8'hb6, 8'hb6, 8'hb6, 8'hb6, 8'hb6, 8'hb6, 8'hb6, 8'hb6, 8'hb6, 8'hb6, 8'h92, 8'h92, 8'h6d, 8'h49, 8'h44},
{8'h68, 8'h6d, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h6d, 8'h6d, 8'h49, 8'h44},
{8'h68, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h49, 8'h49, 8'h44},
{8'h68, 8'h6d, 8'h6d, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h44},
{8'h68, 8'h6d, 8'h6d, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h44},
{8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00}
}; //smiley stone


	
	logic [0:31][0:31][7:0] grass_colors =  {
{8'h68, 8'h68, 8'h64, 8'h64, 8'h64, 8'h64, 8'h44, 8'h88, 8'ha8, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h8c, 8'hac, 8'h8c, 8'h8c, 8'h8c, 8'h8c, 8'h8c, 8'h8c, 8'h8c, 8'h8c, 8'h8c, 8'h8c, 8'h8c, 8'h8c, 8'hac, 8'h8c, 8'h88},
{8'h88, 8'h88, 8'h64, 8'h44, 8'h44, 8'h44, 8'h44, 8'h64, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'hac, 8'hd0, 8'hd0, 8'hb0, 8'hb0, 8'hb0, 8'hb0, 8'hb0, 8'hb0, 8'hb0, 8'hb0, 8'hb0, 8'hb0, 8'hd0, 8'hd0, 8'hac, 8'h88},
{8'h64, 8'h64, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h88, 8'ha8, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88},
{8'h64, 8'h44, 8'h44, 8'h24, 8'h44, 8'h24, 8'h24, 8'h44, 8'h64, 8'h64, 8'h44, 8'h44, 8'h44, 8'h44, 8'h64, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88},
{8'h64, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h24, 8'h44, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88},
{8'h64, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h24, 8'h44, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88},
{8'h64, 8'h44, 8'h24, 8'h24, 8'h24, 8'h24, 8'h24, 8'h44, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88},
{8'h64, 8'h64, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88},
{8'h88, 8'h88, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88},
{8'h88, 8'h88, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88},
{8'h88, 8'h88, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88},
{8'h88, 8'h88, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88},
{8'h88, 8'h88, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88},
{8'h88, 8'h88, 8'h64, 8'h44, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h44, 8'h64, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88},
{8'h88, 8'h88, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88},
{8'hac, 8'hac, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h88, 8'hac},
{8'hac, 8'hb0, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h64, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h40, 8'h8c, 8'hd0},
{8'hac, 8'hac, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h64, 8'h44, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h40, 8'h8c, 8'hd0},
{8'hac, 8'hac, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h64, 8'h44, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h40, 8'h8c, 8'hd0},
{8'hac, 8'hac, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h64, 8'h44, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h40, 8'h8c, 8'hd0},
{8'hac, 8'hac, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h64, 8'h44, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h40, 8'h8c, 8'hd0},
{8'hac, 8'hac, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h64, 8'h44, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h40, 8'h8c, 8'hd0},
{8'hac, 8'hac, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h64, 8'h44, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h40, 8'h8c, 8'hd0},
{8'hac, 8'hac, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h64, 8'h44, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h40, 8'h8c, 8'hd0},
{8'hac, 8'hac, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h64, 8'h44, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h40, 8'h8c, 8'hd0},
{8'hac, 8'hac, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h64, 8'h44, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h40, 8'h8c, 8'hd0},
{8'hac, 8'hac, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h64, 8'h44, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h40, 8'h8c, 8'hd0},
{8'hac, 8'hac, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h64, 8'h44, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h40, 8'h8c, 8'hd0},
{8'hac, 8'hac, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h64, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h40, 8'h88, 8'hd0},
{8'hac, 8'hac, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h44, 8'h8c, 8'hd0},
{8'h68, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'hac, 8'hac, 8'hac, 8'hac, 8'hac, 8'hac, 8'hac, 8'hac, 8'hac, 8'hac, 8'hac, 8'hac, 8'hac, 8'hac, 8'hac, 8'hd5, 8'hda},
{8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h44}
}; //black and brown blocks

logic [0:31][0:31][7:0] wallChange2_colors = {
{8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h84, 8'h84, 8'h84, 8'h84, 8'h84, 8'h88, 8'hb0, 8'hac, 8'hac, 8'hac, 8'h8c, 8'hb0, 8'hd8, 8'hfc, 8'hf8, 8'h98, 8'h14, 8'h14, 8'h8c, 8'hcc, 8'hcc, 8'hac},
{8'h88, 8'h88, 8'h68, 8'h88, 8'h88, 8'h88, 8'h84, 8'h64, 8'h88, 8'hb0, 8'hd4, 8'h70, 8'h30, 8'h90, 8'hd0, 8'hb0, 8'hac, 8'hac, 8'hac, 8'hd0, 8'hd4, 8'hf8, 8'hfc, 8'hfc, 8'hfc, 8'hdc, 8'h9c, 8'h78, 8'h74, 8'h70, 8'h70, 8'h6c},
{8'h88, 8'h64, 8'h40, 8'h40, 8'h40, 8'h60, 8'h60, 8'h60, 8'h64, 8'hf8, 8'hfc, 8'h5c, 8'h18, 8'hbc, 8'hfc, 8'hf4, 8'h88, 8'h88, 8'h84, 8'hd4, 8'hfc, 8'hfc, 8'hfc, 8'hfc, 8'hfc, 8'hfc, 8'hfc, 8'hfc, 8'h3c, 8'h14, 8'h10, 8'h08},
{8'h88, 8'h64, 8'h64, 8'h8c, 8'h8c, 8'h4c, 8'h28, 8'h28, 8'h48, 8'h94, 8'hb8, 8'h38, 8'h14, 8'h78, 8'hb8, 8'h90, 8'h44, 8'h88, 8'hb0, 8'hf8, 8'hfc, 8'hfc, 8'hfc, 8'hfc, 8'hfc, 8'hfc, 8'hdc, 8'h9c, 8'h18, 8'h18, 8'h14, 8'h0c},
{8'h88, 8'h60, 8'h84, 8'hf8, 8'hfc, 8'h58, 8'h14, 8'h10, 8'h0c, 8'h0c, 8'h0c, 8'h0c, 8'h0c, 8'h0c, 8'h0c, 8'h08, 8'h00, 8'h70, 8'hfc, 8'hfc, 8'hfc, 8'hfc, 8'hfc, 8'hfc, 8'hfc, 8'hdc, 8'h38, 8'h18, 8'h18, 8'h18, 8'h18, 8'h10},
{8'h88, 8'h44, 8'h48, 8'hb8, 8'h9c, 8'h38, 8'h18, 8'h34, 8'h50, 8'h10, 8'h10, 8'h10, 8'h10, 8'h10, 8'h10, 8'h0c, 8'h04, 8'h70, 8'hfc, 8'hfc, 8'hfc, 8'hfc, 8'hb8, 8'hb8, 8'hd8, 8'h98, 8'h34, 8'h14, 8'h34, 8'h14, 8'h18, 8'h14},
{8'h88, 8'h0c, 8'h0c, 8'h0c, 8'h10, 8'h14, 8'h18, 8'h9c, 8'hfc, 8'h38, 8'h14, 8'h18, 8'h18, 8'h18, 8'h18, 8'h10, 8'h08, 8'h74, 8'hfc, 8'hfc, 8'hfc, 8'h98, 8'h30, 8'h0c, 8'h0c, 8'h2c, 8'h68, 8'h88, 8'h88, 8'h50, 8'h14, 8'h14},
{8'h88, 8'h0c, 8'h10, 8'h10, 8'h14, 8'h38, 8'h7c, 8'hdc, 8'hfc, 8'h9c, 8'h5c, 8'h5c, 8'h7c, 8'h34, 8'h10, 8'h10, 8'h10, 8'h54, 8'h98, 8'hdc, 8'hfc, 8'hb8, 8'h74, 8'h50, 8'h54, 8'h50, 8'h48, 8'h68, 8'h88, 8'h8c, 8'h50, 8'h50},
{8'h88, 8'h0c, 8'h0c, 8'h14, 8'h18, 8'h9c, 8'hfc, 8'hfc, 8'hfc, 8'hfc, 8'hdc, 8'hfc, 8'hfc, 8'h50, 8'h08, 8'h10, 8'h18, 8'h14, 8'h10, 8'hb8, 8'hfc, 8'hfc, 8'hfc, 8'hdc, 8'hfc, 8'hb4, 8'h2c, 8'h2c, 8'h88, 8'h88, 8'h8c, 8'h6c},
{8'h88, 8'h10, 8'h14, 8'h38, 8'h7c, 8'h9c, 8'hdc, 8'hfc, 8'hfc, 8'hdc, 8'hdc, 8'hd8, 8'hf8, 8'h4c, 8'h00, 8'h0c, 8'h14, 8'h14, 8'h30, 8'h78, 8'hbc, 8'hdc, 8'hdc, 8'hdc, 8'hdc, 8'h98, 8'h14, 8'h10, 8'h4c, 8'h88, 8'h88, 8'ha8},
{8'h88, 8'h14, 8'h18, 8'hbc, 8'hbc, 8'h58, 8'h58, 8'hdc, 8'hfc, 8'h9c, 8'h3c, 8'h50, 8'h4c, 8'h08, 8'h04, 8'h08, 8'h08, 8'h50, 8'hd8, 8'h9c, 8'h58, 8'h58, 8'h58, 8'h58, 8'h5c, 8'h38, 8'h18, 8'h14, 8'h0c, 8'h48, 8'h68, 8'ha8},
{8'h8c, 8'h18, 8'h18, 8'hbc, 8'hdc, 8'h58, 8'h38, 8'h9c, 8'hdc, 8'h38, 8'h14, 8'h08, 8'h04, 8'h04, 8'h04, 8'h04, 8'h04, 8'h70, 8'hf8, 8'h78, 8'h18, 8'h18, 8'h14, 8'h18, 8'h18, 8'h18, 8'h18, 8'h14, 8'h14, 8'h2c, 8'h6c, 8'ha8},
{8'h88, 8'h18, 8'h18, 8'h38, 8'h58, 8'hbc, 8'hdc, 8'h7c, 8'h38, 8'h0c, 8'h08, 8'h08, 8'h0c, 8'h0c, 8'h0c, 8'h0c, 8'h0c, 8'h08, 8'h48, 8'h10, 8'h18, 8'h14, 8'h10, 8'h10, 8'h18, 8'h14, 8'h10, 8'h10, 8'h14, 8'h34, 8'h6c, 8'ha8},
{8'h88, 8'h18, 8'h18, 8'h18, 8'h38, 8'hbc, 8'hdc, 8'h58, 8'h14, 8'h08, 8'h00, 8'h0c, 8'h10, 8'h10, 8'h10, 8'h10, 8'h10, 8'h0c, 8'h04, 8'h0c, 8'h14, 8'h14, 8'h10, 8'h10, 8'h18, 8'h14, 8'h10, 8'h10, 8'h18, 8'h34, 8'h6c, 8'ha8},
{8'h88, 8'h18, 8'h18, 8'h18, 8'h18, 8'h3c, 8'h58, 8'h50, 8'h48, 8'h44, 8'h40, 8'h10, 8'h18, 8'h14, 8'h14, 8'h14, 8'h18, 8'h10, 8'h08, 8'h08, 8'h08, 8'h10, 8'h14, 8'h14, 8'h10, 8'h10, 8'h14, 8'h14, 8'h14, 8'h30, 8'h6c, 8'ha8},
{8'h8c, 8'h14, 8'h18, 8'h18, 8'h18, 8'h18, 8'h14, 8'h48, 8'h60, 8'h60, 8'h44, 8'h30, 8'h1c, 8'h18, 8'h18, 8'h18, 8'h1c, 8'h14, 8'h10, 8'h08, 8'h04, 8'h0c, 8'h14, 8'h14, 8'h0c, 8'h10, 8'h18, 8'h18, 8'h10, 8'h2c, 8'h68, 8'ha8},
{8'h8c, 8'h10, 8'h14, 8'h18, 8'h18, 8'h30, 8'h6c, 8'h68, 8'h64, 8'h2c, 8'h10, 8'h78, 8'hdc, 8'h38, 8'h18, 8'h58, 8'hdc, 8'h78, 8'h18, 8'h0c, 8'h04, 8'h08, 8'h0c, 8'h0c, 8'h0c, 8'h10, 8'h10, 8'h10, 8'h10, 8'h0c, 8'h0c, 8'h6c},
{8'hb0, 8'h2c, 8'h0c, 8'h18, 8'h14, 8'h6c, 8'ha4, 8'ha8, 8'hac, 8'h38, 8'h1c, 8'hdc, 8'hfc, 8'h9c, 8'h18, 8'h9c, 8'hfc, 8'h9c, 8'h18, 8'h0c, 8'h04, 8'h04, 8'h04, 8'h08, 8'h0c, 8'h0c, 8'h0c, 8'h0c, 8'h0c, 8'h0c, 8'h0c, 8'h2c},
{8'hac, 8'h68, 8'h4c, 8'h18, 8'h18, 8'h6c, 8'ha8, 8'hd0, 8'hd4, 8'h98, 8'h9c, 8'hfc, 8'hfc, 8'hdc, 8'h9c, 8'h9c, 8'h7c, 8'h54, 8'h10, 8'h08, 8'h24, 8'h24, 8'h24, 8'h24, 8'h28, 8'h28, 8'h0c, 8'h10, 8'h10, 8'h0c, 8'h0c, 8'h2c},
{8'hcc, 8'ha8, 8'h88, 8'h14, 8'h14, 8'h6c, 8'hac, 8'hf8, 8'hfc, 8'hfc, 8'hfc, 8'hfc, 8'hfc, 8'hfc, 8'hfc, 8'h9c, 8'h18, 8'h10, 8'h04, 8'h20, 8'h40, 8'h40, 8'h40, 8'h40, 8'h60, 8'h44, 8'h0c, 8'h0c, 8'h0c, 8'h0c, 8'h08, 8'h28},
{8'hac, 8'ha8, 8'h88, 8'h10, 8'h10, 8'h6c, 8'hac, 8'hf8, 8'hfc, 8'hfc, 8'hfc, 8'hbc, 8'h78, 8'hdc, 8'hfc, 8'h98, 8'h10, 8'h08, 8'h04, 8'h24, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h28, 8'h28, 8'h28, 8'h08, 8'h04, 8'h28},
{8'hac, 8'h88, 8'h68, 8'h0c, 8'h0c, 8'h68, 8'hac, 8'hf8, 8'hfc, 8'hfc, 8'hfc, 8'h38, 8'h18, 8'h9c, 8'hfc, 8'h90, 8'h00, 8'h00, 8'h40, 8'h44, 8'h64, 8'h44, 8'h44, 8'h44, 8'h40, 8'h40, 8'h40, 8'h40, 8'h40, 8'h24, 8'h04, 8'h28},
{8'hac, 8'h88, 8'h88, 8'h68, 8'h68, 8'h88, 8'h88, 8'hac, 8'hb0, 8'h78, 8'h5c, 8'h9c, 8'hbc, 8'h7c, 8'h5c, 8'h30, 8'h00, 8'h24, 8'h44, 8'h64, 8'h64, 8'h44, 8'h44, 8'h20, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h20, 8'h48},
{8'hac, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h68, 8'h14, 8'h1c, 8'hbc, 8'hfc, 8'h7c, 8'h18, 8'h0c, 8'h40, 8'h44, 8'h64, 8'h64, 8'h64, 8'h44, 8'h44, 8'h20, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h20, 8'h68},
{8'hac, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h6c, 8'h50, 8'h78, 8'h7c, 8'h54, 8'h4c, 8'h48, 8'h40, 8'h40, 8'h44, 8'h44, 8'h44, 8'h20, 8'h20, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h44},
{8'hac, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h34, 8'h1c, 8'h50, 8'ha4, 8'h64, 8'h40, 8'h44, 8'h44, 8'h44, 8'h44, 8'h20, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h24},
{8'hac, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h6c, 8'h30, 8'h50, 8'h50, 8'h28, 8'h00, 8'h20, 8'h44, 8'h20, 8'h20, 8'h20, 8'h20, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h44},
{8'hac, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'ha8, 8'ha4, 8'h34, 8'h1c, 8'h0c, 8'h00, 8'h00, 8'h44, 8'h20, 8'h00, 8'h00, 8'h44, 8'h20, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h20, 8'h68},
{8'hac, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'ha8, 8'h70, 8'h34, 8'h08, 8'h00, 8'h00, 8'h20, 8'h00, 8'h00, 8'h00, 8'h20, 8'h20, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h20, 8'h20, 8'h68},
{8'hac, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h44, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h20, 8'h44, 8'h44, 8'h44, 8'h24, 8'h44, 8'h44, 8'h88},
{8'hac, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h44, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h20, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h88},
{8'hac, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h88, 8'h44, 8'h00, 8'h00, 8'h00, 8'h20, 8'h20, 8'h44, 8'h24, 8'h44, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h64, 8'h44, 8'h88}
}; //leaf


logic [0:31][0:31][7:0] wallChange1_colors =   {
{8'h4c, 8'h4c, 8'h4c, 8'h48, 8'h48, 8'h90, 8'hb4, 8'h94, 8'h4c, 8'h4c, 8'h4c, 8'h48, 8'h48, 8'h90, 8'h94, 8'h94, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h48, 8'h90, 8'h94, 8'h94, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h48, 8'h90, 8'h94, 8'hb4},
{8'h4c, 8'h28, 8'h24, 8'h20, 8'h6c, 8'hb9, 8'h91, 8'h90, 8'h4c, 8'h48, 8'h24, 8'h20, 8'h6c, 8'hb9, 8'hb5, 8'h95, 8'h91, 8'h95, 8'h95, 8'h91, 8'h71, 8'hb9, 8'h91, 8'h90, 8'h4c, 8'h48, 8'h24, 8'h24, 8'h48, 8'hb9, 8'h95, 8'h94},
{8'h90, 8'h6c, 8'h24, 8'h48, 8'hb8, 8'hb5, 8'h91, 8'h94, 8'h90, 8'h6c, 8'h28, 8'h6d, 8'hb9, 8'h95, 8'h95, 8'h95, 8'h95, 8'h95, 8'h95, 8'h95, 8'h99, 8'h95, 8'h95, 8'h94, 8'h70, 8'h70, 8'h28, 8'h24, 8'h94, 8'hb9, 8'h91, 8'h94},
{8'h68, 8'h6c, 8'h48, 8'h70, 8'hb8, 8'hb4, 8'hb5, 8'h94, 8'h48, 8'h6c, 8'h91, 8'hb9, 8'h95, 8'h95, 8'h71, 8'h75, 8'h95, 8'h95, 8'h95, 8'h95, 8'h95, 8'h75, 8'h99, 8'h99, 8'h91, 8'h6c, 8'h48, 8'h4c, 8'hb8, 8'hb8, 8'h95, 8'h94},
{8'hb9, 8'hd9, 8'h94, 8'h94, 8'hb4, 8'hb4, 8'h90, 8'h4c, 8'h95, 8'hb5, 8'h95, 8'h71, 8'h95, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h95, 8'h95, 8'h75, 8'h70, 8'h70, 8'h74, 8'h75, 8'h95, 8'hb9, 8'h94, 8'hb8, 8'hb4, 8'h94, 8'h48},
{8'hd9, 8'hb5, 8'h94, 8'hb4, 8'h94, 8'hb8, 8'h70, 8'h4c, 8'h95, 8'h75, 8'h71, 8'h70, 8'h70, 8'h70, 8'h70, 8'h75, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'hb4, 8'h94, 8'hb8, 8'h94, 8'h4c},
{8'h94, 8'hb9, 8'h70, 8'hb4, 8'h94, 8'h90, 8'h95, 8'h95, 8'h71, 8'h70, 8'h71, 8'h50, 8'h70, 8'h70, 8'h71, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h50, 8'h70, 8'h70, 8'h70, 8'h50, 8'h70, 8'h50, 8'h95, 8'hb4, 8'h94, 8'h90, 8'hb4},
{8'h00, 8'h6c, 8'hb9, 8'hb4, 8'h94, 8'h94, 8'h91, 8'h95, 8'h95, 8'h70, 8'h50, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h71, 8'h70, 8'h70, 8'h70, 8'h50, 8'h4c, 8'h50, 8'h70, 8'h70, 8'h50, 8'h94, 8'hb4, 8'h90, 8'h90},
{8'h24, 8'h90, 8'h91, 8'hb4, 8'h94, 8'h95, 8'h95, 8'h95, 8'h70, 8'h70, 8'h70, 8'h70, 8'h71, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h71, 8'h70, 8'h70, 8'h71, 8'h70, 8'h50, 8'h4c, 8'h70, 8'h50, 8'h4c, 8'h70, 8'h90, 8'h90, 8'h90},
{8'h6c, 8'h94, 8'h6c, 8'h6c, 8'h95, 8'h95, 8'h95, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h50, 8'h70, 8'h4c, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h50, 8'h70, 8'h71, 8'h70, 8'h48, 8'h6c},
{8'h4c, 8'h48, 8'h28, 8'h48, 8'h71, 8'hb5, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h50, 8'h4c, 8'h70, 8'h70, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h50, 8'h4c, 8'h4c, 8'h4c, 8'h94, 8'hb4, 8'hb4},
{8'h70, 8'h48, 8'h24, 8'h48, 8'h95, 8'h95, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h4c, 8'h4c, 8'h50, 8'h50, 8'h4c, 8'h70, 8'h4c, 8'h4c, 8'h4c, 8'h50, 8'h4c, 8'h70, 8'h50, 8'h50, 8'h4c, 8'h95, 8'h91, 8'h94},
{8'h91, 8'h6c, 8'h24, 8'h71, 8'h95, 8'h70, 8'h70, 8'h70, 8'h70, 8'h4c, 8'h4c, 8'h70, 8'h4c, 8'h70, 8'h4c, 8'h70, 8'h4c, 8'h4c, 8'h50, 8'h50, 8'h70, 8'h70, 8'h70, 8'h70, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h4d, 8'h91, 8'h94},
{8'h6c, 8'h90, 8'h70, 8'h95, 8'h95, 8'h95, 8'h70, 8'h70, 8'h95, 8'h70, 8'h70, 8'h70, 8'h50, 8'h70, 8'h70, 8'h50, 8'h4c, 8'h50, 8'h50, 8'h4c, 8'h2c, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h70, 8'h4d, 8'h95, 8'h94},
{8'hd9, 8'hd9, 8'hb9, 8'h95, 8'h94, 8'h70, 8'h71, 8'h70, 8'h70, 8'h70, 8'h74, 8'h70, 8'h4c, 8'h4c, 8'h50, 8'h50, 8'h70, 8'h4c, 8'h50, 8'h4c, 8'h28, 8'h50, 8'h50, 8'h4c, 8'h4c, 8'h50, 8'h4c, 8'h70, 8'h4c, 8'h4d, 8'h94, 8'h28},
{8'hd9, 8'hb5, 8'h90, 8'h95, 8'h95, 8'h71, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h4c, 8'h4c, 8'h70, 8'h50, 8'h70, 8'h50, 8'h4c, 8'h50, 8'h70, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h4d, 8'h70, 8'h70},
{8'h6c, 8'hb8, 8'h94, 8'h95, 8'h95, 8'h71, 8'h70, 8'h28, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h50, 8'h70, 8'h50, 8'h4c, 8'h4c, 8'h2c, 8'h28, 8'h2c, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h50, 8'h4c, 8'h4c, 8'h71, 8'h94},
{8'h00, 8'h4c, 8'hb9, 8'h95, 8'h95, 8'h71, 8'h70, 8'h4c, 8'h70, 8'h70, 8'h70, 8'h4c, 8'h4c, 8'h70, 8'h4c, 8'h50, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h70, 8'h4c, 8'h2c, 8'h4c, 8'h4c, 8'h2c, 8'h28, 8'h70, 8'h94},
{8'h28, 8'hb4, 8'h91, 8'h95, 8'h95, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h4c, 8'h4c, 8'h70, 8'h70, 8'h50, 8'h4c, 8'h50, 8'h4c, 8'h50, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h70, 8'h4c, 8'h2c, 8'h4c, 8'h4c, 8'h28, 8'h29, 8'h6c, 8'h90},
{8'h6c, 8'h94, 8'h4c, 8'h91, 8'h94, 8'h70, 8'h70, 8'h70, 8'h4c, 8'h4c, 8'h4c, 8'h70, 8'h70, 8'h50, 8'h50, 8'h50, 8'h70, 8'h4c, 8'h70, 8'h4c, 8'h50, 8'h4c, 8'h4c, 8'h4c, 8'h2c, 8'h4c, 8'h70, 8'h4c, 8'h28, 8'h4c, 8'h6c, 8'h6c},
{8'h4c, 8'h28, 8'h28, 8'h48, 8'h95, 8'h70, 8'h70, 8'h50, 8'h70, 8'h50, 8'h70, 8'h70, 8'h50, 8'h70, 8'h50, 8'h70, 8'h50, 8'h50, 8'h50, 8'h4c, 8'h4c, 8'h28, 8'h4c, 8'h4c, 8'h28, 8'h28, 8'h4c, 8'h28, 8'h2c, 8'h4d, 8'h95, 8'hb4},
{8'h70, 8'h4c, 8'h24, 8'h24, 8'h95, 8'h94, 8'h70, 8'h50, 8'h4c, 8'h4c, 8'h70, 8'h4c, 8'h70, 8'h70, 8'h4c, 8'h70, 8'h4c, 8'h4c, 8'h4c, 8'h28, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h28, 8'h28, 8'h28, 8'h2c, 8'h28, 8'h4d, 8'h91, 8'h94},
{8'h6d, 8'h6c, 8'h24, 8'h6c, 8'h95, 8'h95, 8'h70, 8'h70, 8'h4c, 8'h70, 8'h70, 8'h4c, 8'h70, 8'h50, 8'h4c, 8'h70, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h28, 8'h2c, 8'h4c, 8'h2c, 8'h28, 8'h28, 8'h71, 8'h95, 8'h94},
{8'h90, 8'hb5, 8'h70, 8'h90, 8'h95, 8'h95, 8'h95, 8'h4c, 8'h50, 8'h70, 8'h70, 8'h50, 8'h70, 8'h4c, 8'h50, 8'h4c, 8'h4c, 8'h70, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h2c, 8'h28, 8'h28, 8'h28, 8'h2c, 8'h70, 8'hb4, 8'h90},
{8'hd9, 8'hd9, 8'hb8, 8'h94, 8'h95, 8'h95, 8'h95, 8'h70, 8'h70, 8'h70, 8'h70, 8'h70, 8'h4c, 8'h4c, 8'h50, 8'h50, 8'h70, 8'h4c, 8'h4c, 8'h4c, 8'h28, 8'h4c, 8'h4c, 8'h4c, 8'h2c, 8'h28, 8'h2c, 8'h28, 8'h2d, 8'h94, 8'h94, 8'h24},
{8'hb9, 8'hb5, 8'h70, 8'hb4, 8'h94, 8'h94, 8'h95, 8'h95, 8'h74, 8'h70, 8'h70, 8'h50, 8'h4c, 8'h4c, 8'h70, 8'h70, 8'h4c, 8'h50, 8'h4c, 8'h28, 8'h28, 8'h4c, 8'h2c, 8'h4c, 8'h28, 8'h28, 8'h2c, 8'h28, 8'h71, 8'hb4, 8'h94, 8'h94},
{8'h48, 8'h94, 8'h94, 8'hb4, 8'h94, 8'h90, 8'h90, 8'h71, 8'h74, 8'h70, 8'h70, 8'h50, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h48, 8'h4c, 8'h4c, 8'h2c, 8'h4c, 8'h4c, 8'h4c, 8'h28, 8'h28, 8'h28, 8'h4d, 8'h94, 8'h94, 8'h70, 8'h90},
{8'h00, 8'h6c, 8'hb9, 8'hb4, 8'h94, 8'h94, 8'h94, 8'h94, 8'h95, 8'h70, 8'h50, 8'h70, 8'h4c, 8'h4c, 8'h70, 8'h4c, 8'h70, 8'h4c, 8'h4c, 8'h4c, 8'h28, 8'h2c, 8'h28, 8'h2c, 8'h2c, 8'h2c, 8'h2d, 8'h90, 8'h94, 8'h94, 8'h94, 8'h94},
{8'h48, 8'hb9, 8'h6c, 8'h90, 8'hb4, 8'h6c, 8'h6c, 8'h6c, 8'h6c, 8'h95, 8'h4c, 8'h70, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h28, 8'h2c, 8'h28, 8'h28, 8'h28, 8'h2c, 8'h2d, 8'h4d, 8'h90, 8'hb4, 8'h70, 8'h4c, 8'h6c},
{8'h4c, 8'h70, 8'h4c, 8'h4c, 8'h6c, 8'h70, 8'h90, 8'h70, 8'h4c, 8'h95, 8'h71, 8'h4c, 8'h4c, 8'h4c, 8'h4d, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h4c, 8'h2c, 8'h2c, 8'h2c, 8'h28, 8'h4d, 8'h6c, 8'h4c, 8'h4c, 8'h6c, 8'h90, 8'h90, 8'h91},
{8'h4c, 8'h28, 8'h24, 8'h24, 8'h68, 8'hb9, 8'hb5, 8'h90, 8'h4c, 8'h4c, 8'h28, 8'h24, 8'h48, 8'hb9, 8'h91, 8'h4d, 8'h28, 8'h4c, 8'h4c, 8'h4c, 8'h2c, 8'h6d, 8'h71, 8'h71, 8'h4c, 8'h48, 8'h24, 8'h24, 8'h44, 8'hb9, 8'hb5, 8'h94},
{8'h90, 8'h6c, 8'h24, 8'h24, 8'hb8, 8'hb5, 8'h91, 8'h94, 8'h70, 8'h6c, 8'h24, 8'h24, 8'hb4, 8'hb5, 8'h91, 8'h94, 8'h70, 8'h71, 8'h48, 8'h24, 8'h70, 8'h91, 8'h91, 8'h94, 8'h70, 8'h70, 8'h48, 8'h24, 8'h94, 8'hb9, 8'h91, 8'hb4}
}; //bush


logic[0:31][0:31][7:0] EXPLOSION_colors = {
{8'hbb, 8'hbf, 8'hbb, 8'hbb, 8'hbf, 8'hbf, 8'hbb, 8'h77, 8'h57, 8'h57, 8'h57, 8'h57, 8'h53, 8'h57, 8'h57, 8'h57, 8'h53, 8'h57, 8'h57, 8'h57, 8'h57, 8'h77, 8'hbb, 8'hdf, 8'hff, 8'hff, 8'hdf, 8'hdf, 8'hdf, 8'hbb, 8'h9b, 8'h77},
{8'h9b, 8'hbb, 8'hbf, 8'hbf, 8'hbf, 8'hdf, 8'hdf, 8'hbb, 8'h77, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h53, 8'h53, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h77, 8'h77, 8'hbb, 8'hff, 8'hbb, 8'h9b, 8'h9b, 8'h7b, 8'h77, 8'h77},
{8'h77, 8'h77, 8'hbb, 8'hbf, 8'hbb, 8'hbb, 8'h9b, 8'h9b, 8'h77, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h53, 8'h53, 8'h53, 8'h53, 8'h57, 8'h57, 8'h57, 8'h57, 8'h77, 8'h77, 8'hdf, 8'hff, 8'hbf, 8'h9b, 8'h77, 8'h77, 8'h77},
{8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h57, 8'h57, 8'h57, 8'h57, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h57, 8'h57, 8'h57, 8'h77, 8'h77, 8'h9b, 8'hff, 8'hdf, 8'h9b, 8'h77, 8'h77, 8'h77},
{8'h77, 8'h77, 8'h77, 8'h57, 8'h77, 8'h77, 8'h77, 8'h57, 8'h57, 8'h57, 8'h57, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h57, 8'h57, 8'h77, 8'h77, 8'h9b, 8'hdf, 8'hdf, 8'h9b, 8'h7b, 8'h77, 8'h77},
{8'h77, 8'h77, 8'h77, 8'h57, 8'h57, 8'h77, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h57, 8'h57, 8'h77, 8'h77, 8'h9b, 8'hbb, 8'h9b, 8'h9b, 8'h77, 8'h77, 8'h77},
{8'h77, 8'h77, 8'h57, 8'h77, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h57, 8'h57, 8'h57, 8'h57, 8'h77, 8'h9b, 8'h9b, 8'h9b, 8'h77, 8'h77, 8'h77, 8'h57},
{8'h77, 8'h77, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h57, 8'h57, 8'h57, 8'h57, 8'h7b, 8'h9b, 8'h9b, 8'h77, 8'h77, 8'h77, 8'h57, 8'h57},
{8'h57, 8'h57, 8'h53, 8'h57, 8'h57, 8'h57, 8'h57, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h57, 8'h57, 8'h57, 8'h57, 8'h77, 8'h9b, 8'h9b, 8'h7b, 8'h77, 8'h77, 8'h57, 8'h57, 8'h57},
{8'h53, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h77, 8'h9b, 8'h7b, 8'h77, 8'h77, 8'h77, 8'h57, 8'h77, 8'h57},
{8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h53, 8'h57, 8'h57, 8'h53, 8'h53, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h77, 8'h9b, 8'h7b, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77},
{8'h57, 8'h57, 8'h57, 8'h57, 8'h77, 8'h77, 8'h77, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h77, 8'h77, 8'h9b, 8'h9b, 8'h9b, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h7b},
{8'h77, 8'h77, 8'h77, 8'h7b, 8'h7b, 8'h77, 8'h77, 8'h77, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h9b, 8'h9b, 8'h9b, 8'h9b, 8'h77, 8'h77, 8'h9b, 8'h9b, 8'h9b},
{8'h77, 8'h77, 8'h9b, 8'hbb, 8'hbb, 8'h9b, 8'h9b, 8'h77, 8'h77, 8'h77, 8'h77, 8'h57, 8'h57, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h9b, 8'hbb, 8'h9b, 8'h9b, 8'h9b, 8'h9b, 8'h77},
{8'h57, 8'h77, 8'h77, 8'h9b, 8'hdf, 8'hdf, 8'h9b, 8'h9b, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h9b, 8'h9b, 8'h9b, 8'h77, 8'h77, 8'h77},
{8'h57, 8'h77, 8'h9b, 8'hdf, 8'hdf, 8'hbb, 8'h77, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h57, 8'h77, 8'h9b, 8'h9b, 8'h7b, 8'h77, 8'h77, 8'h77, 8'h57},
{8'h77, 8'h9b, 8'hdf, 8'hbb, 8'h77, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h53, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h9b, 8'hbb, 8'h9b, 8'h77, 8'h77, 8'h77, 8'h57, 8'h57, 8'h57},
{8'h9b, 8'hdf, 8'h9b, 8'h77, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h53, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h9b, 8'h9b, 8'h9b, 8'h9b, 8'h9b, 8'h77, 8'h77, 8'h77, 8'h57, 8'h57, 8'h57, 8'h57},
{8'hdf, 8'h9b, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h77, 8'h77, 8'h77, 8'h9b, 8'hbb, 8'h9b, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h57, 8'h57},
{8'h9b, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h77, 8'h77, 8'h77, 8'h9b, 8'hbb, 8'h9b, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h9b, 8'h9b, 8'hbb, 8'hbb, 8'hbb, 8'hbb},
{8'h77, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h77, 8'h77, 8'h9b, 8'h9b, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h9b, 8'hbb, 8'hdf, 8'hdf, 8'hbb, 8'hbb, 8'h9b, 8'h9b, 8'h9b},
{8'h77, 8'h57, 8'h57, 8'h57, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h57, 8'h57, 8'h57, 8'h57, 8'h77, 8'h7b, 8'hbb, 8'hbf, 8'h9b, 8'h9b, 8'h9b, 8'h9b, 8'hbb, 8'hbf, 8'hbb, 8'hbb, 8'h97, 8'h77, 8'h77, 8'h57, 8'h57, 8'h57, 8'h57},
{8'h77, 8'h57, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h57, 8'h57, 8'h77, 8'h77, 8'h9b, 8'hbb, 8'hdf, 8'hff, 8'hbf, 8'hbb, 8'hbb, 8'hbb, 8'hbb, 8'h9b, 8'h9b, 8'h77, 8'h77, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57},
{8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h57, 8'h77, 8'h7b, 8'h9b, 8'hbb, 8'hdf, 8'hff, 8'hff, 8'hff, 8'hbf, 8'hbb, 8'h9b, 8'h9b, 8'h77, 8'h77, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h53},
{8'h9b, 8'h7b, 8'h77, 8'h77, 8'h77, 8'h57, 8'h77, 8'h77, 8'h9b, 8'h9b, 8'hbf, 8'hdf, 8'hdf, 8'hdf, 8'hff, 8'hdf, 8'hbb, 8'h77, 8'h77, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h53, 8'h53, 8'h53},
{8'h9b, 8'h9b, 8'h77, 8'h77, 8'h57, 8'h57, 8'h77, 8'h77, 8'h9b, 8'hdf, 8'hdf, 8'hdf, 8'hdf, 8'hdf, 8'hbb, 8'h9b, 8'h77, 8'h77, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h53, 8'h53, 8'h57, 8'h57, 8'h53},
{8'h9b, 8'h7b, 8'h77, 8'h77, 8'h57, 8'h57, 8'h77, 8'h77, 8'hbb, 8'hff, 8'hff, 8'hdf, 8'hff, 8'hdf, 8'hbb, 8'h77, 8'h77, 8'h77, 8'h77, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h53, 8'h57, 8'h57, 8'h57, 8'h57},
{8'h7b, 8'h77, 8'h77, 8'h77, 8'h57, 8'h57, 8'h77, 8'h77, 8'h9b, 8'hdf, 8'hff, 8'hff, 8'hff, 8'hff, 8'hdf, 8'h77, 8'h77, 8'h77, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h53},
{8'h77, 8'h77, 8'h77, 8'h77, 8'h57, 8'h57, 8'h77, 8'h77, 8'h7b, 8'hbb, 8'hff, 8'hff, 8'hff, 8'hff, 8'hdf, 8'h9b, 8'h77, 8'h77, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53},
{8'h77, 8'h77, 8'h77, 8'h57, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h9b, 8'hff, 8'hff, 8'hdf, 8'hdf, 8'hdf, 8'h9b, 8'h77, 8'h77, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53},
{8'h77, 8'h77, 8'h77, 8'h77, 8'h57, 8'h57, 8'h77, 8'h77, 8'h9b, 8'hdf, 8'hdf, 8'hdf, 8'hbf, 8'hbb, 8'hbf, 8'h9b, 8'h77, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h53, 8'h53, 8'h53, 8'h53, 8'h53, 8'h52, 8'h52},
{8'h77, 8'h57, 8'h57, 8'h77, 8'h77, 8'h77, 8'h77, 8'h7b, 8'hbb, 8'hff, 8'hdf, 8'hbf, 8'hbb, 8'hbb, 8'hbb, 8'h9b, 8'h77, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h57, 8'h53, 8'h53, 8'h53, 8'h53, 8'h52, 8'h52, 8'h52}
};
 //water
logic[0:31][0:31][7:0] mine_colors =  {
{8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00},
{8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h24, 8'h24, 8'h24, 8'h00, 8'h00, 8'h00, 8'h00, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24, 8'h00, 8'h00, 8'h00, 8'h00, 8'h24, 8'h24, 8'h24, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00},
{8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24, 8'h00, 8'h00, 8'h00, 8'h00, 8'h24, 8'h24, 8'h24, 8'h00, 8'h00, 8'h00, 8'h00, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00},
{8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24, 8'h00, 8'h00, 8'h24, 8'h24, 8'h92, 8'h92, 8'h24, 8'h24, 8'h24, 8'h00, 8'h00, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00},
{8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24, 8'h24, 8'h24, 8'h24, 8'h24, 8'h6d, 8'h6d, 8'h24, 8'h24, 8'h24, 8'h24, 8'h24, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00},
{8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h24, 8'h24, 8'h24, 8'h92, 8'h24, 8'h24, 8'h24, 8'h24, 8'h24, 8'h24, 8'h24, 8'h24, 8'h24, 8'h24, 8'h24, 8'h92, 8'h24, 8'h24, 8'h24, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00},
{8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h24, 8'h6d, 8'h24, 8'h24, 8'h24, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h24, 8'h6d, 8'h6d, 8'h6d, 8'h24, 8'h00, 8'h00, 8'h00, 8'h24, 8'h24, 8'h24, 8'h00},
{8'h00, 8'h00, 8'h24, 8'h24, 8'h24, 8'h00, 8'h00, 8'h24, 8'h24, 8'h24, 8'h24, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h6d, 8'h24, 8'h24, 8'h24, 8'h00, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24},
{8'h00, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24, 8'h24, 8'h24, 8'h24, 8'h24, 8'h49, 8'h49, 8'hdb, 8'hdb, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h49, 8'h49, 8'h49, 8'h49, 8'h24, 8'h24, 8'h24, 8'h24, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24},
{8'h00, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24, 8'h24, 8'h24, 8'h24, 8'h49, 8'h49, 8'hdb, 8'hdb, 8'hdb, 8'hdb, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h49, 8'h49, 8'h49, 8'h24, 8'h24, 8'h24, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24},
{8'h00, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24, 8'h6d, 8'h24, 8'h49, 8'h49, 8'hdb, 8'hdb, 8'hdb, 8'hdb, 8'hdb, 8'hdb, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h49, 8'h49, 8'h49, 8'h6d, 8'h6d, 8'h92, 8'h24, 8'h24, 8'h24, 8'h00},
{8'h00, 8'h00, 8'h24, 8'h24, 8'h24, 8'h6d, 8'h24, 8'h49, 8'h49, 8'h49, 8'hdb, 8'hdb, 8'hdb, 8'hdb, 8'hdb, 8'hdb, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h49, 8'h49, 8'h49, 8'h6d, 8'h24, 8'h24, 8'h00, 8'h00, 8'h00},
{8'h00, 8'h00, 8'h00, 8'h00, 8'h24, 8'h24, 8'h24, 8'h49, 8'h49, 8'h6d, 8'h6d, 8'hdb, 8'hdb, 8'hdb, 8'hdb, 8'h92, 8'h92, 8'h92, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h49, 8'h49, 8'h24, 8'h24, 8'h24, 8'h00, 8'h00, 8'h00},
{8'h00, 8'h00, 8'h00, 8'h24, 8'h24, 8'h24, 8'h49, 8'h49, 8'h49, 8'h6d, 8'h6d, 8'h6d, 8'hdb, 8'hdb, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h49, 8'h49, 8'h49, 8'h24, 8'h24, 8'h24, 8'h00, 8'h00},
{8'h24, 8'h24, 8'h00, 8'h24, 8'h24, 8'h24, 8'h49, 8'h49, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h49, 8'h49, 8'h24, 8'h24, 8'h24, 8'h00, 8'h24},
{8'hb6, 8'hb6, 8'h24, 8'h92, 8'h6d, 8'h24, 8'h49, 8'h49, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h49, 8'h49, 8'h24, 8'h24, 8'h24, 8'h24, 8'hb6},
{8'hb6, 8'hb6, 8'h24, 8'h92, 8'h6d, 8'h24, 8'h49, 8'h49, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h49, 8'h49, 8'h24, 8'h6d, 8'h92, 8'h24, 8'hb6},
{8'hb6, 8'hb6, 8'h24, 8'h24, 8'h24, 8'h24, 8'h49, 8'h49, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h49, 8'h49, 8'h24, 8'h6d, 8'h92, 8'h24, 8'hb6},
{8'h24, 8'h24, 8'h00, 8'h24, 8'h24, 8'h24, 8'h49, 8'h49, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h49, 8'h49, 8'h24, 8'h24, 8'h24, 8'h00, 8'h24},
{8'h00, 8'h00, 8'h00, 8'h24, 8'h24, 8'h24, 8'h49, 8'h49, 8'h49, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h92, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h49, 8'h49, 8'h49, 8'h24, 8'h24, 8'h24, 8'h00, 8'h00},
{8'h00, 8'h00, 8'h00, 8'h00, 8'h24, 8'h24, 8'h6d, 8'h49, 8'h49, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h92, 8'h92, 8'h92, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h49, 8'h49, 8'h24, 8'h24, 8'h24, 8'h00, 8'h00, 8'h00},
{8'h00, 8'h00, 8'h24, 8'h24, 8'h24, 8'h6d, 8'h6d, 8'h92, 8'h49, 8'h49, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h49, 8'h49, 8'h49, 8'h24, 8'h6d, 8'h24, 8'h24, 8'h24, 8'h00},
{8'h00, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24, 8'h24, 8'h24, 8'h49, 8'h49, 8'h49, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h49, 8'h49, 8'h49, 8'h24, 8'h6d, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24},
{8'h00, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24, 8'h24, 8'h24, 8'h24, 8'h49, 8'h49, 8'h49, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h49, 8'h49, 8'h49, 8'h24, 8'h24, 8'h24, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24},
{8'h00, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24, 8'h24, 8'h24, 8'h24, 8'h24, 8'h49, 8'h49, 8'h49, 8'h49, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h6d, 8'h49, 8'h49, 8'h49, 8'h49, 8'h24, 8'h24, 8'h24, 8'h24, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24},
{8'h00, 8'h00, 8'h24, 8'h24, 8'h24, 8'h00, 8'h00, 8'h24, 8'h24, 8'h24, 8'h24, 8'h92, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h24, 8'h24, 8'h24, 8'h24, 8'h00, 8'h00, 8'h24, 8'h24, 8'h24, 8'h00},
{8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h24, 8'h24, 8'h6d, 8'h6d, 8'h6d, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h49, 8'h24, 8'h24, 8'h24, 8'h6d, 8'h24, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00},
{8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h24, 8'h24, 8'h24, 8'h6d, 8'h24, 8'h24, 8'h24, 8'h24, 8'h24, 8'h24, 8'h24, 8'h24, 8'h24, 8'h24, 8'h92, 8'h24, 8'h24, 8'h24, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00},
{8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24, 8'h24, 8'h24, 8'h24, 8'h24, 8'h6d, 8'h6d, 8'h24, 8'h24, 8'h24, 8'h24, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00},
{8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24, 8'h00, 8'h24, 8'h24, 8'h24, 8'h92, 8'h92, 8'h24, 8'h24, 8'h00, 8'h00, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00},
{8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24, 8'h00, 8'h00, 8'h00, 8'h24, 8'h24, 8'h24, 8'h00, 8'h00, 8'h00, 8'h00, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00},
{8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h24, 8'h24, 8'h24, 8'h00, 8'h00, 8'h00, 8'h24, 8'hb6, 8'hb6, 8'hb6, 8'h24, 8'h00, 8'h00, 8'h00, 8'h00, 8'h24, 8'h24, 8'h24, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00, 8'h00}
}; // mine




	always_ff@(posedge clk or negedge resetN)  begin
	if(!resetN) begin
		RGBout <=	8'h00;
		end
		else begin 
				            RGBout <= TRANSPARENT_ENCODING ; // default 

    if (InsideRectangle == 1'b1 ) 	// only if inside the external bracket 
		begin
						case(MazeBiMapMask[offsetY[8:5] ][offsetX[9:5]]) //object code in the maze
						//-----
						stone:
						//-----
								RGBout <= stone_colors[offsetY[4:0]][offsetX[4:0]];

						//-----
						GRASS:
						//-----
								RGBout <= grass_colors[offsetY[4:0]][offsetX[4:0]];
						//-----
						wallChange1:
						//-----
								RGBout <= wallChange1_colors[offsetY[4:0]][offsetX[4:0]];
						//-----
						wallChange2:
						//-----
								RGBout <= wallChange2_colors[offsetY[4:0]][offsetX[4:0]];
						//-----
						EXPLOSION:
						//-----
							   RGBout <= EXPLOSION_colors[offsetY[4:0]][offsetX[4:0]];
						//-----
						mine:
						//-----
							   RGBout <= mine_colors[offsetY[4:0]][offsetX[4:0]];		
						default:
						      RGBout <= TRANSPARENT_ENCODING;

						endcase 
            end						
		 end 
end 


assign stoneWallDrawReq = ((MazeBiMapMask[offsetY[8:5] ][offsetX[9:5]] == stone) &(RGBout != TRANSPARENT_ENCODING )) ? 1'b1 : 1'b0 ; 
assign grassDrawReq = ((MazeBiMapMask[offsetY[8:5] ][offsetX[9:5]] == GRASS)&(RGBout != TRANSPARENT_ENCODING )) ? 1'b1 : 1'b0 ;  
assign wallChange1DrawReq = ((MazeBiMapMask[offsetY[8:5] ][offsetX[9:5]] == wallChange1)&(RGBout != TRANSPARENT_ENCODING )) ? 1'b1 : 1'b0 ;   
assign wallChange2DrawReq = ((MazeBiMapMask[offsetY[8:5] ][offsetX[9:5]] == wallChange2)&(RGBout != TRANSPARENT_ENCODING )) ? 1'b1 : 1'b0 ;   
assign EXPLOSIONDrawReq = ((MazeBiMapMask[offsetY[8:5] ][offsetX[9:5]] == EXPLOSION)&(RGBout != TRANSPARENT_ENCODING )) ? 1'b1 : 1'b0 ;   
assign mineDrawReq = ((MazeBiMapMask[offsetY[8:5] ][offsetX[9:5]] == mine)&(RGBout != TRANSPARENT_ENCODING )) ? 1'b1 : 1'b0 ;   




endmodule
