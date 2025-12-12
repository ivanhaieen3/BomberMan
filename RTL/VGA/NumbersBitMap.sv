// created by Avishai Davidson
module NumbersBitMap (
	input logic clk,
	input logic resetN,
	input logic [10:0] offsetX,
	input logic [10:0] offsetY,
	input logic InsideRectangle,

   output logic grassDrawReq,	
	output logic stoneWallDrawReq,
	output logic wallChange1DrawReq,
	output logic wallChange2DrawReq,

	output logic [7:0] RGBout, 
	output logic [3:0] HitEdgeCode
);

localparam  logic	[3:0] SWALL = 4'b0110;
localparam  logic	[3:0] GRASS = 4'b0000;
localparam  logic	[3:0] EMPTY =  4'hFF;
localparam  logic	[3:0] wallChange1 = 4'b0011;
localparam  logic	[3:0] wallChange2 = 4'b0001;


logic[0:15][0:19][3:0] MazeBiMapMask;






localparam logic [7:0] TRANSPARENT_ENCODING = 8'hFF;
logic transperent_flag = 1'b0;




always_ff@(posedge clk or negedge resetN)
begin
	if(!resetN) begin
		RGBout <=	8'h00;
 MazeBiMapMask =
{
  {EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY,  EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY},
  {EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY,  EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY, EMPTY},
  {SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL,  SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL},
  {SWALL, GRASS, GRASS, GRASS, wallChange2, GRASS, GRASS, GRASS, GRASS, GRASS,  GRASS, GRASS, GRASS, GRASS, GRASS, wallChange2, GRASS, GRASS, GRASS, SWALL},
  {SWALL, SWALL, GRASS, GRASS, GRASS, SWALL, wallChange1, GRASS, wallChange1, SWALL,  wallChange2, GRASS, GRASS, SWALL, GRASS, GRASS, GRASS, SWALL, GRASS, SWALL},
  {SWALL, GRASS, GRASS, SWALL, GRASS, GRASS, GRASS, SWALL, GRASS, GRASS,  GRASS, SWALL, GRASS, GRASS, GRASS, SWALL, GRASS, wallChange2, GRASS, SWALL},
  {SWALL, SWALL, GRASS, GRASS, GRASS, SWALL, GRASS, wallChange2, GRASS, SWALL,   GRASS, GRASS, wallChange1, SWALL, GRASS, GRASS, GRASS, SWALL, GRASS, SWALL},
  {SWALL, GRASS, GRASS, SWALL, wallChange2, GRASS, GRASS, SWALL, GRASS, GRASS,   GRASS, SWALL, GRASS, GRASS, wallChange2, SWALL, GRASS, GRASS, GRASS, SWALL},
  {SWALL, SWALL, wallChange1, GRASS, GRASS, SWALL, GRASS, GRASS, GRASS, SWALL,   GRASS, GRASS, GRASS, SWALL, wallChange2, GRASS, GRASS, SWALL, GRASS, SWALL},
  {SWALL, GRASS, GRASS, SWALL, GRASS, GRASS, GRASS, SWALL, GRASS, GRASS,   GRASS, SWALL, GRASS, GRASS, GRASS, SWALL, GRASS, GRASS, GRASS, SWALL},
  {SWALL, SWALL, GRASS, GRASS, GRASS, SWALL, GRASS, GRASS, GRASS, SWALL,  wallChange2, GRASS, GRASS, SWALL, GRASS, GRASS, GRASS, SWALL, GRASS, SWALL},
  {SWALL, GRASS, GRASS, SWALL, GRASS, GRASS, GRASS, SWALL, GRASS, GRASS,  GRASS, SWALL, GRASS, wallChange1, GRASS, SWALL, GRASS, GRASS, GRASS, SWALL},
  {SWALL, SWALL, wallChange1, GRASS, wallChange2, SWALL, GRASS, GRASS, wallChange2, SWALL, GRASS, GRASS, GRASS, SWALL, GRASS, GRASS, GRASS, SWALL, GRASS, SWALL},
  {SWALL, GRASS, GRASS, SWALL, GRASS, GRASS, GRASS, SWALL, GRASS, GRASS,GRASS, SWALL, GRASS, GRASS, GRASS, SWALL, GRASS, GRASS, GRASS, SWALL},

  {SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL},
  {SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL,SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL, SWALL}
};



		
	end
	else begin
		RGBout <= TRANSPARENT_ENCODING ; // default 
		
		if (InsideRectangle == 1'b1 ) 	// only if inside the external bracket 
		begin
						case(MazeBiMapMask[offsetY[8:5] ][offsetX[9:5]]) //object code in the maze
						//-----
						SWALL:
						//-----
								RGBout <= sWall_colors[offsetY[4:0]][offsetX[4:0]];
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
						endcase      	
						      
		
	     end

	end
end
logic[0:31][0:31][7:0] sWall_colors = {
	{8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24},
	{8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24},
	{8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24},
	{8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24},
	{8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h24,8'h24,8'h6d,8'h6d,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24},
	{8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h24,8'h24,8'h6d,8'h6d,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24},
	{8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24},
	{8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24},
	{8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24},
	{8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24},
	{8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h6d,8'h6d,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24},
	{8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h6d,8'h6d,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24},
	{8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24},
	{8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24},
	{8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h24,8'h24},
	{8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h24,8'h24},
	{8'h24,8'h24,8'h24,8'h24,8'h6d,8'h6d,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24},
	{8'h24,8'h24,8'h24,8'h24,8'h6d,8'h6d,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24},
	{8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24},
	{8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24},
	{8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24},
	{8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24},
	{8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24},
	{8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24},
	{8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24},
	{8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24},
	{8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24},
	{8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24},
	{8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24},
	{8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h6d,8'h24,8'h24},
	{8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24},
	{8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24,8'h24}};

	
	logic [0:31][0:31][7:0] grass_colors = {
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} },
{ {32{8'h5C}} }
};

logic [0:31][0:31][7:0] wallChange2_colors = {
	{8'hac,8'h24,8'h00,8'hac,8'hac,8'hac,8'hac,8'hb0,8'hac,8'h20,8'h00,8'h8c,8'hac,8'hac,8'hac,8'hac,8'hac,8'hb0,8'hd0,8'h64,8'h00,8'h64,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'h64,8'h20,8'hac,8'hd4},
	{8'hac,8'h24,8'h00,8'hac,8'hac,8'hac,8'hac,8'hd4,8'hd4,8'h20,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hb0,8'hf4,8'h64,8'h00,8'h64,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd4,8'h8c,8'h20,8'hac,8'hb0},
	{8'hac,8'h24,8'h00,8'hac,8'hac,8'hac,8'hac,8'hb0,8'hd4,8'h20,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hf4,8'h64,8'h00,8'h64,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'h8c,8'h20,8'hac,8'hac},
	{8'h20,8'h00,8'h20,8'hac,8'hac,8'hac,8'hac,8'hb0,8'hd4,8'h20,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h00,8'h64,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h24,8'hcc,8'hac},
	{8'h00,8'h00,8'h20,8'hac,8'hac,8'hac,8'hac,8'hac,8'hb0,8'h20,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h00,8'h64,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h00,8'h20,8'h20},
	{8'hac,8'h20,8'h00,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h24,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h00,8'h64,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h00,8'h64,8'h6c},
	{8'hac,8'h20,8'h00,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h24,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h00,8'h64,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h20,8'hd0,8'hd4},
	{8'hac,8'h20,8'h00,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h24,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h00,8'h64,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h20,8'hac,8'hac},
	{8'hac,8'h20,8'h00,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h24,8'h00,8'h8c,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hcc,8'h64,8'h00,8'h64,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h20,8'hac,8'hac},
	{8'hac,8'h20,8'h00,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h24,8'h00,8'h64,8'h84,8'h64,8'h84,8'h84,8'h84,8'h84,8'h84,8'h20,8'h00,8'h64,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h20,8'hac,8'hac},
	{8'hac,8'h20,8'h00,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h24,8'h00,8'h24,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h20,8'h00,8'h64,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h20,8'hac,8'hac},
	{8'hac,8'h20,8'h20,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h00,8'h8c,8'hcc,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hf4,8'h64,8'h00,8'h64,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h20,8'hac,8'hac},
	{8'hac,8'h20,8'h20,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hf4,8'h64,8'h00,8'h64,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h20,8'hac,8'hac},
	{8'hac,8'h20,8'h20,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hf4,8'h64,8'h00,8'h64,8'hcc,8'hac,8'hac,8'hac,8'hac,8'hcc,8'h84,8'h20,8'hac,8'hac},
	{8'hac,8'h20,8'h20,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hf4,8'h64,8'h00,8'h20,8'h84,8'h64,8'h64,8'h64,8'h64,8'h8c,8'h64,8'h20,8'hac,8'hac},
	{8'hac,8'h20,8'h20,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd4,8'h64,8'h00,8'h00,8'h00,8'h00,8'h00,8'h00,8'h00,8'h00,8'h00,8'h20,8'hac,8'hac},
	{8'hac,8'h20,8'h20,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h24,8'h00,8'h64,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h20,8'hac,8'hac},
	{8'hac,8'h20,8'h20,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h24,8'h00,8'h64,8'hac,8'hac,8'hac,8'hac,8'hac,8'hf4,8'h8c,8'h20,8'hac,8'hac},
	{8'hac,8'h20,8'h20,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h24,8'h00,8'h64,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd4,8'h8c,8'h20,8'hac,8'hac},
	{8'hac,8'h20,8'h20,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h24,8'h00,8'h64,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'h8c,8'h20,8'hac,8'hac},
	{8'hac,8'h20,8'h20,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h24,8'h00,8'h64,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd0,8'h8c,8'h20,8'hac,8'hac},
	{8'hac,8'h20,8'h20,8'hcc,8'hac,8'hac,8'hac,8'hac,8'hcc,8'h64,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h24,8'h00,8'h64,8'hac,8'hac,8'hac,8'hac,8'hac,8'hb0,8'h8c,8'h20,8'hac,8'hac},
	{8'hac,8'h20,8'h00,8'h64,8'h64,8'h64,8'h64,8'h64,8'h64,8'h20,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h24,8'h00,8'h64,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h20,8'hac,8'hac},
	{8'hac,8'h20,8'h00,8'h20,8'h20,8'h20,8'h20,8'h20,8'h20,8'h00,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h24,8'h00,8'h64,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h84,8'h20,8'hac,8'hac},
	{8'hac,8'h20,8'h20,8'hac,8'hac,8'hac,8'hac,8'hd0,8'hf4,8'h64,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h24,8'h00,8'h64,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h84,8'h20,8'hac,8'hac},
	{8'hac,8'h20,8'h20,8'hac,8'hac,8'hac,8'hac,8'hb0,8'hf4,8'h6c,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h24,8'h00,8'h64,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h84,8'h20,8'hac,8'hac},
	{8'hac,8'h20,8'h20,8'hac,8'hac,8'hac,8'hac,8'hac,8'hd4,8'h6c,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h24,8'h00,8'h64,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h84,8'h20,8'hac,8'hac},
	{8'hac,8'h20,8'h20,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h24,8'h00,8'h64,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h84,8'h20,8'hac,8'hac},
	{8'h24,8'h00,8'h20,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h24,8'h00,8'h24,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h84,8'h20,8'hac,8'hac},
	{8'h00,8'h00,8'h20,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h24,8'h00,8'h24,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h84,8'h00,8'h00,8'h00},
	{8'hac,8'h20,8'h20,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h24,8'h00,8'h24,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h84,8'h00,8'h84,8'h84},
	{8'hac,8'h20,8'h20,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h64,8'h00,8'h84,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h24,8'h00,8'h24,8'hac,8'hac,8'hac,8'hac,8'hac,8'hac,8'h84,8'h20,8'hac,8'hac}};



logic [0:31][0:31][7:0] wallChange1_colors = {
 {8'h88, 8'hD1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hAC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'h84, 8'hA8, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'h84},
	{8'hA8, 8'hD1, 8'hAC, 8'hD1, 8'hD1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hAC, 8'hF1, 8'hCC, 8'hF1, 8'h88, 8'hA8, 8'hAC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'hCC, 8'h84},
	{8'hA8, 8'hCD, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hAC, 8'hF1, 8'hCC, 8'hD1, 8'h88, 8'hA8, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'hD0, 8'hD0, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'hD1, 8'h84},
	{8'hA8, 8'hCC, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hAC, 8'hF1, 8'hD1, 8'hD1, 8'hA8, 8'hA8, 8'hAC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'hD1, 8'hCC, 8'hF1, 8'h84},
	{8'hAC, 8'hCD, 8'hCC, 8'hD1, 8'hAC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hD1, 8'h88, 8'hA8, 8'hAC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'hCC, 8'hD1, 8'hD1, 8'hAC, 8'hF1, 8'h84},
	{8'hAC, 8'hCC, 8'hD1, 8'hD1, 8'hCC, 8'hF1, 8'hD1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'hF1, 8'hCD, 8'h88, 8'hAC, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hD1, 8'hCC, 8'hF1, 8'hCC, 8'hD0, 8'hD1, 8'hCC, 8'hF1, 8'hAC, 8'hF1, 8'h88},
	{8'hAC, 8'hCC, 8'hD1, 8'hD1, 8'hD1, 8'hF1, 8'hCC, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hD0, 8'hCD, 8'hF1, 8'hCD, 8'hA8, 8'hAC, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hD1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'h88},
	{8'hCC, 8'hCC, 8'hD1, 8'hCC, 8'hCC, 8'hD1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hD1, 8'hCC, 8'hD1, 8'hD1, 8'hA8, 8'hAC, 8'hCC, 8'hD1, 8'hAC, 8'hD1, 8'hF1, 8'hCC, 8'hCC, 8'hD1, 8'hCC, 8'hF1, 8'hAC, 8'hF1, 8'hCC, 8'hF1, 8'h88},
	{8'hAC, 8'hAC, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'hD1, 8'hA8, 8'hAC, 8'hD1, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'h88},
	{8'hAC, 8'hAC, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'hD1, 8'hA8, 8'hAC, 8'hD1, 8'hD1, 8'hF1, 8'hCC, 8'hD1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'hA8},
	{8'hA8, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hD1, 8'hCC, 8'hF1, 8'hD1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'hD1, 8'hAC, 8'hAC, 8'hD1, 8'hCC, 8'hF1, 8'hCC, 8'hD0, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hA8},
	{8'hA8, 8'hCD, 8'hF1, 8'hAC, 8'hF1, 8'hCC, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hAC, 8'hF1, 8'hCD, 8'hCD, 8'hD1, 8'hAC, 8'hAC, 8'hD1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hA8},
	{8'hA8, 8'hCD, 8'hD1, 8'hCC, 8'hF1, 8'hCC, 8'hD0, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hD1, 8'hCC, 8'hD1, 8'hA8, 8'hAC, 8'hD1, 8'hD1, 8'hD1, 8'hF5, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hA8},
	{8'hA8, 8'hCD, 8'hCD, 8'hD1, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hD1, 8'hCC, 8'hD1, 8'hF1, 8'hCC, 8'hCD, 8'hA8, 8'hAC, 8'hCC, 8'hD1, 8'hD1, 8'hF1, 8'hAC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hA8},
	{8'hA8, 8'hCD, 8'hCC, 8'hD1, 8'hD1, 8'hCC, 8'hF1, 8'hD1, 8'hCC, 8'hCC, 8'hD1, 8'hCC, 8'hF1, 8'hCC, 8'hCD, 8'hA8, 8'hA8, 8'hCC, 8'hF1, 8'hD1, 8'hCC, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hA8},
	{8'hA8, 8'hCC, 8'hAC, 8'hF1, 8'hCC, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'hD1, 8'hF1, 8'hAC, 8'hF1, 8'hCC, 8'hCC, 8'hA8, 8'hA8, 8'hCC, 8'hF1, 8'hF1, 8'hAC, 8'hD1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hA8},
	{8'hAC, 8'hCC, 8'hAC, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hAC, 8'hF1, 8'hD0, 8'hD1, 8'hCD, 8'hCC, 8'hA8, 8'hA8, 8'hCC, 8'hD1, 8'hCC, 8'hCC, 8'hF1, 8'hCC, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hAC, 8'hF1, 8'hCC, 8'hF1, 8'hA8},
	{8'hAC, 8'hCC, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hD1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'hCC, 8'hCD, 8'h88, 8'hA8, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'h88},
	{8'hAC, 8'hCC, 8'hD1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hD0, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'h88, 8'hA8, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hD1, 8'hCC, 8'hF1, 8'hD1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'h88},
	{8'hAC, 8'hCC, 8'hF1, 8'hD1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hD1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'h88, 8'hA8, 8'hAC, 8'hF1, 8'hAC, 8'hF1, 8'hCC, 8'hCC, 8'hF1, 8'hCC, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'h88},
	{8'hAC, 8'hAC, 8'hF1, 8'hD1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hAC, 8'hD1, 8'h88, 8'hA8, 8'hCC, 8'hF1, 8'hAC, 8'hF1, 8'hCC, 8'hD1, 8'hF1, 8'hCC, 8'hD1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'h88},
	{8'hA8, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hAC, 8'hD1, 8'h88, 8'hA8, 8'hCC, 8'hF1, 8'hAC, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hAC, 8'hD1, 8'h88},
	{8'hA8, 8'hCC, 8'hD1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'hCD, 8'hD1, 8'h88, 8'hA8, 8'hCD, 8'hF1, 8'hAC, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'h88},
	{8'hA8, 8'hCD, 8'hD1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hCC, 8'hF1, 8'hD1, 8'hA8, 8'hA8, 8'hD1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hD1, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'hA8},
	{8'hA8, 8'hCC, 8'hD1, 8'hCC, 8'hF1, 8'hAC, 8'hD1, 8'hD1, 8'hF1, 8'hD0, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hAC, 8'hA8, 8'hF5, 8'hD1, 8'hCC, 8'hD1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hAC, 8'hF1, 8'hCC, 8'hD1, 8'hA8},
	{8'hA8, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hF1, 8'hD0, 8'hCC, 8'hD1, 8'hCC, 8'hD1, 8'hCC, 8'hAC, 8'hA8, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hAC},
	{8'hA8, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hD1, 8'hAC, 8'hA8, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hD1, 8'hD1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hAC},
	{8'hA8, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hD1, 8'hAC, 8'hA8, 8'hAC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'hF1, 8'hD1, 8'hCC, 8'hD1, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'hAC},
	{8'hA8, 8'hCD, 8'hF1, 8'hAC, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hD0, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'hCD, 8'hA8, 8'hA8, 8'hAC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'hAC},
	{8'hA8, 8'hCD, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'hCD, 8'h88, 8'hA8, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hD1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'hA8},
	{8'hA8, 8'hCD, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'hD1, 8'h88, 8'hA8, 8'hD1, 8'hD1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'hCC, 8'hCC, 8'h88},
	{8'hA8, 8'hCD, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hD0, 8'hCC, 8'hF1, 8'hCC, 8'hD1, 8'hCC, 8'hD1, 8'hD1, 8'h88, 8'hA8, 8'hF1, 8'hCC, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hF1, 8'hCC, 8'hCC, 8'h88}
};


assign stoneWallDrawReq = ((MazeBiMapMask[offsetY[8:5] ][offsetX[9:5]] == SWALL)&(RGBout != TRANSPARENT_ENCODING )) ? 1'b1 : 1'b0 ;   
assign grassDrawReq = ((MazeBiMapMask[offsetY[8:5] ][offsetX[9:5]] == GRASS)&(RGBout != TRANSPARENT_ENCODING )) ? 1'b1 : 1'b0 ;  
assign wallChange1DrawReq = ((MazeBiMapMask[offsetY[8:5] ][offsetX[9:5]] == wallChange1)&(RGBout != TRANSPARENT_ENCODING )) ? 1'b1 : 1'b0 ;   
assign wallChange2DrawReq = ((MazeBiMapMask[offsetY[8:5] ][offsetX[9:5]] == wallChange2)&(RGBout != TRANSPARENT_ENCODING )) ? 1'b1 : 1'b0 ;   
 


endmodule
