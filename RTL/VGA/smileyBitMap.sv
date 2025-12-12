// created by Avishai Davidson
module smileyBITMap (
	input logic clk,
	input logic resetN,
	input logic [10:0] offsetX,
	input logic [10:0] offsetY,
	input logic InsideRectangle,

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
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'h69, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'h24, 8'h24, 8'h44, 8'h48, 8'h24, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'h68, 8'had, 8'hd1, 8'hd5, 8'hd1, 8'h8d, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'h89, 8'had, 8'hf5, 8'hf6, 8'hf6, 8'hb1, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'h8d, 8'h68, 8'h44, 8'h8d, 8'hb1, 8'h68, 8'h8d, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'h89, 8'h8d, 8'h68, 8'h68, 8'had, 8'h88, 8'had, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'h89, 8'h8d, 8'had, 8'had, 8'hd1, 8'hd1, 8'hd1, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'h8d, 8'had, 8'h64, 8'h8d, 8'hf5, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'h76, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'h6d, 8'h68, 8'h68, 8'h68, 8'h8d, 8'had, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'h68, 8'h68, 8'h44, 8'h44, 8'h88, 8'h8d, 8'h8d, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'h76, 8'h9b, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'h49, 8'h24, 8'h44, 8'h48, 8'h68, 8'h44, 8'h44, 8'h88, 8'h8c, 8'hb1, 8'hff, 8'hff, 8'hff, 8'hff, 8'h96, 8'h76, 8'h9b, 8'h9b, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'h29, 8'h49, 8'h68, 8'h44, 8'h68, 8'h8d, 8'h8c, 8'had, 8'h8d, 8'h8d, 8'h44, 8'hff, 8'hff, 8'hff, 8'h72, 8'h76, 8'h97, 8'h9b, 8'h97, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'h4d, 8'h29, 8'hd1, 8'hd1, 8'h88, 8'h44, 8'h8d, 8'h8d, 8'h29, 8'h8d, 8'h88, 8'h48, 8'hff, 8'hff, 8'hff, 8'h76, 8'h97, 8'h97, 8'h77, 8'h96, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'h48, 8'h69, 8'hd1, 8'hd1, 8'h88, 8'h44, 8'h44, 8'h8d, 8'h29, 8'h8d, 8'h68, 8'h24, 8'h29, 8'hff, 8'hff, 8'hff, 8'h9b, 8'h77, 8'h92, 8'hb1, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hb1, 8'h89, 8'h88, 8'had, 8'had, 8'h20, 8'h44, 8'h44, 8'h69, 8'h29, 8'h8d, 8'h44, 8'h24, 8'h6d, 8'hff, 8'hff, 8'hb1, 8'hb1, 8'h8d, 8'had, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'h89, 8'h68, 8'h68, 8'h8d, 8'h24, 8'h20, 8'h44, 8'h44, 8'h69, 8'h49, 8'h68, 8'h44, 8'h68, 8'hac, 8'had, 8'h8d, 8'h88, 8'hb1, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'h68, 8'h68, 8'hff, 8'hff, 8'h20, 8'h20, 8'h24, 8'h44, 8'h68, 8'h68, 8'h68, 8'hff, 8'hff, 8'h68, 8'h68, 8'h8d, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'h24, 8'h20, 8'h24, 8'h44, 8'h48, 8'h48, 8'h44, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'h6d, 8'h48, 8'h68, 8'h44, 8'h64, 8'h44, 8'h44, 8'h68, 8'h8d, 8'h69, 8'h49, 8'h6e, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'h6d, 8'h25, 8'h29, 8'h49, 8'h69, 8'h49, 8'h25, 8'h25, 8'h24, 8'h24, 8'h04, 8'h29, 8'h29, 8'h49, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'h49, 8'h25, 8'h29, 8'h29, 8'h29, 8'h24, 8'h24, 8'h04, 8'h00, 8'h44, 8'h44, 8'h29, 8'h29, 8'h29, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'h24, 8'h25, 8'h29, 8'h29, 8'h44, 8'h44, 8'h20, 8'h44, 8'h24, 8'h44, 8'h24, 8'h25, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'h24, 8'h04, 8'h24, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h44, 8'h48, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'h20, 8'h20, 8'h20, 8'h24, 8'h44, 8'h44, 8'h44, 8'h68, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
{8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'h69, 8'h48, 8'hff, 8'hff, 8'h6d, 8'h24, 8'h24, 8'h6d, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff, 8'hff},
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

		if (InsideRectangle && object_colors[offsetY][offsetX] != 8'hff) begin
			RGBout <= object_colors[offsetY][offsetX];
			HitEdgeCode <= hit_colors[offsetY >> OBJECT_HEIGHT_Y_DIVIDER][offsetX >> OBJECT_WIDTH_X_DIVIDER];
			transperent_flag = 1'b1;
		end
	end
end

assign drawingRequest = transperent_flag ? 1'b1 : 1'b0;

endmodule
