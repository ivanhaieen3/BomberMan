module BombMatrixBitMap (
	input logic clk,
	input logic resetN,
	input logic [10:0] offsetX,
	input logic [10:0] offsetY,
	input logic InsideRectangle,
	input logic bomb_is_placed,
	

	output logic drawingRequest, 
	output logic [7:0] RGBout, 
	output logic [3:0] HitEdgeCode
);

localparam int OBJECT_NUMBER_OF_X_BITS = 5;
localparam int OBJECT_NUMBER_OF_Y_BITS = 5;

localparam int OBJECT_HEIGHT_Y = 1 << OBJECT_NUMBER_OF_Y_BITS;
localparam int OBJECT_WIDTH_X  = 1 << OBJECT_NUMBER_OF_X_BITS;

localparam int OBJECT_HEIGHT_Y_DIVIDER = OBJECT_NUMBER_OF_Y_BITS - 3;
localparam int OBJECT_WIDTH_X_DIVIDER  = OBJECT_NUMBER_OF_X_BITS - 3;

localparam logic [7:0] TRANSPARENT_ENCODING = 8'hFF;
logic transperent_flag = 1'b0;
logic [0:OBJECT_HEIGHT_Y-1][0:OBJECT_WIDTH_X-1][7:0] object_colors =  {
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hdf, 8'hdf, 8'hdb, 8'hdf, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hdb, 8'hdf, 8'hdf, 8'hdb, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hbb, 8'hbb, 8'hdf, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hdb, 8'h97, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hbb, 8'h97, 8'hdf, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hdf, 8'hdf, 8'hdb, 8'hbb, 8'hbb, 8'hbb, 8'hbb, 8'hdf, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hdf, 8'hdf, 8'hbb, 8'h9b, 8'h97, 8'h97, 8'h97, 8'hbb, 8'hbf, 8'hbb, 8'hdf, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hdb, 8'h97, 8'h77, 8'h53, 8'h57, 8'h53, 8'h32, 8'h52, 8'h77, 8'h9b, 8'hbb, 8'hdb, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hdf, 8'hbb, 8'h9b, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h77, 8'h57, 8'h57, 8'h57, 8'h9b, 8'hbb, 8'hdb, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hdf, 8'hbb, 8'h77, 8'h9b, 8'h9b, 8'h77, 8'h77, 8'h9b, 8'h9b, 8'h9b, 8'h7b, 8'h7b, 8'h77, 8'h57, 8'h97, 8'hbb, 8'hdf, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hbf, 8'h77, 8'h9b, 8'h9b, 8'h77, 8'h9b, 8'h9b, 8'hbb, 8'hbb, 8'hbb, 8'hbb, 8'h9b, 8'h9b, 8'h7b, 8'h77, 8'h9b, 8'hbb, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hdf, 8'h9b, 8'h77, 8'h9b, 8'h9b, 8'h9b, 8'hbb, 8'hbb, 8'hbb, 8'hbb, 8'hbb, 8'hbb, 8'hbb, 8'hbb, 8'hbb, 8'h7b, 8'h77, 8'hbb, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hdf, 8'h9b, 8'h97, 8'h77, 8'h9b, 8'hbb, 8'hbb, 8'hbb, 8'hbf, 8'hbf, 8'hbb, 8'hbb, 8'hbb, 8'hbb, 8'hbb, 8'h9b, 8'h77, 8'h9b, 8'hdf, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hdf, 8'h9b, 8'h77, 8'h77, 8'h9b, 8'hbb, 8'hbb, 8'hbf, 8'hbf, 8'hbf, 8'hbf, 8'hbb, 8'hbb, 8'hbf, 8'hbf, 8'hbb, 8'h77, 8'h9b, 8'hdb, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hbf, 8'h77, 8'h77, 8'h77, 8'h9b, 8'hbb, 8'hbb, 8'hbf, 8'hbf, 8'hbf, 8'hbf, 8'hbf, 8'hbf, 8'hbf, 8'hbf, 8'hdf, 8'h9b, 8'h9b, 8'hdb, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hdf, 8'h77, 8'h57, 8'h77, 8'h9b, 8'hbb, 8'hbb, 8'hbb, 8'hbf, 8'hbf, 8'hbf, 8'hbf, 8'hbb, 8'hbf, 8'hdf, 8'hdf, 8'h9b, 8'h9b, 8'hdb, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hbb, 8'h57, 8'h57, 8'h77, 8'h9b, 8'h9b, 8'hbb, 8'hbb, 8'hbf, 8'hbf, 8'hbf, 8'hbf, 8'hbf, 8'hbf, 8'hdf, 8'hdf, 8'hbf, 8'hbf, 8'hdb, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hdb, 8'h9b, 8'h57, 8'h77, 8'h9b, 8'h9b, 8'h9b, 8'hbb, 8'hbb, 8'hbf, 8'hbf, 8'hbb, 8'hbf, 8'hdf, 8'hdf, 8'hdf, 8'hbb, 8'hdf, 8'hdf, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hbb, 8'h52, 8'h57, 8'h77, 8'h9b, 8'h9b, 8'hbb, 8'hbb, 8'hbb, 8'hbb, 8'hbf, 8'hbf, 8'hdf, 8'hdf, 8'hdf, 8'hbf, 8'hdb, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hbb, 8'h77, 8'h32, 8'h77, 8'h9b, 8'h9b, 8'h9b, 8'hbb, 8'hbb, 8'hbf, 8'hbf, 8'hdf, 8'hdf, 8'hdf, 8'hbf, 8'hdf, 8'hdf, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hbb, 8'h77, 8'h53, 8'h77, 8'h9b, 8'h9b, 8'hbb, 8'hbb, 8'hbf, 8'hdf, 8'hdf, 8'hbb, 8'hbf, 8'hdf, 8'hdf, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hdb, 8'hbb, 8'h97, 8'h77, 8'h77, 8'h77, 8'h9b, 8'h9b, 8'h9b, 8'h9b, 8'hbb, 8'h9b, 8'hdf, 8'hdf, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hdf, 8'hbb, 8'h9b, 8'h97, 8'h77, 8'h77, 8'h9b, 8'h9b, 8'h9b, 8'hbf, 8'hdb, 8'hdf, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hdb, 8'hbb, 8'h97, 8'hbb, 8'hbb, 8'hbb, 8'hbb, 8'hdb, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff}
};
logic [0:7][0:7][3:0] hit_colors = {
	32'hC4444446,
	32'h8C444462,
	32'h88C44622,
	32'h888C6222,
	32'h88893222,
	32'h88911322,
	32'h89111132,
	32'h91111113
};

always_ff @(posedge clk or negedge resetN) begin
	if (!resetN) begin
		RGBout <= 8'h00;
		HitEdgeCode <= 4'h0;
		transperent_flag = 1'b0;
	end else begin
		RGBout <= TRANSPARENT_ENCODING;
		HitEdgeCode <= 4'h0;
		transperent_flag = 1'b0;

		if ( bomb_is_placed && InsideRectangle && object_colors[offsetY][offsetX] != 8'hff) begin
			RGBout <= object_colors[offsetY][offsetX];
			HitEdgeCode <= hit_colors[offsetY >> OBJECT_HEIGHT_Y_DIVIDER][offsetX >> OBJECT_WIDTH_X_DIVIDER];
			transperent_flag = 1'b1;
		end
	end
end

assign drawingRequest = (transperent_flag && bomb_is_placed ) ? 1'b1 : 1'b0;

endmodule



