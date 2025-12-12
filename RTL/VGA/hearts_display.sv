// created by Avishai Davidson
module hearts_display (
	input logic clk,
	input logic resetN,
	input logic [10:0] pixelX,
   input logic [10:0] pixelY,
	input logic [1:0] hearts,

	output logic HeartDrawingRequest, 
	output logic [7:0] RGBhearts 
);

localparam HEART_WIDTH = 32;
localparam HEART_HEIGHT = 32;
localparam HEART_SPACING = 8;
localparam OFFSET_X = 16;	 
localparam OFFSET_Y = 4; // This is where the top of the hearts will be drawn
	 
	 
localparam logic [7:0] TRANSPARENT_ENCODING = 8'hFF;
logic [0:HEART_HEIGHT-1][0:HEART_WIDTH-1][7:0] heart_bitmap = {
	{8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF},
	{8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'h64, 8'hA4, 8'hE4, 8'hE4, 8'hE4, 8'hC4, 8'h84, 8'h20, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'h64, 8'hA4, 8'hE4, 8'hE4, 8'hE4, 8'hC4, 8'h64, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF},
	{8'hFF, 8'hFF, 8'hFF, 8'h20, 8'hA4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'h64, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'h64, 8'hC4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hC4, 8'h40, 8'hFF, 8'hFF, 8'hFF},
	{8'hFF, 8'hFF, 8'h20, 8'hC4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE9, 8'h84, 8'hFF, 8'hFF, 8'h64, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'h40, 8'hFF, 8'hFF},
	{8'hFF, 8'hFF, 8'hA4, 8'hC4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE9, 8'h60, 8'h40, 8'hE9, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'h20, 8'hFF},
	{8'hFF, 8'h64, 8'hC4, 8'hC4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hC4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hA4, 8'hFF},
	{8'h20, 8'hA4, 8'hC4, 8'hC4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE9, 8'hE9, 8'hE9, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'h20},
	{8'h44, 8'hA4, 8'hA4, 8'hC4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE9, 8'hED, 8'hED, 8'hE9, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'h84},
	{8'h64, 8'hA4, 8'hA4, 8'hC4, 8'hE4, 8'hE0, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE9, 8'hF2, 8'hF2, 8'hF2, 8'hE9, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hC4},
	{8'h84, 8'h84, 8'hA4, 8'hC4, 8'hC0, 8'hE0, 8'hE0, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE9, 8'hED, 8'hF2, 8'hF6, 8'hF6, 8'hED, 8'hE9, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4},
	{8'h84, 8'h84, 8'hA4, 8'hC4, 8'hC0, 8'hE0, 8'hE0, 8'hE0, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE9, 8'hE9, 8'hE9, 8'hE9, 8'hE9, 8'hED, 8'hF2, 8'hF2, 8'hF2, 8'hED, 8'hE9, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4},
	{8'h84, 8'h84, 8'hA4, 8'hA4, 8'hC0, 8'hC0, 8'hE0, 8'hE0, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE9, 8'hE9, 8'hE9, 8'hE9, 8'hED, 8'hED, 8'hED, 8'hED, 8'hE9, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4},
	{8'h84, 8'h84, 8'h84, 8'hA4, 8'hC0, 8'hC0, 8'hC0, 8'hE0, 8'hE0, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE9, 8'hE9, 8'hE9, 8'hE9, 8'hE9, 8'hE9, 8'hE9, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hA4},
	{8'h64, 8'h84, 8'h84, 8'h84, 8'hA4, 8'hC0, 8'hC0, 8'hC0, 8'hE0, 8'hE0, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'h84},
	{8'h40, 8'h84, 8'h84, 8'h84, 8'hA4, 8'hA0, 8'hC0, 8'hC0, 8'hC0, 8'hE0, 8'hE0, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'h40},
	{8'hFF, 8'h84, 8'h84, 8'h84, 8'h84, 8'hA0, 8'hA0, 8'hC0, 8'hC0, 8'hC0, 8'hE0, 8'hE0, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hA4, 8'hFF},
	{8'hFF, 8'h44, 8'h84, 8'h84, 8'h84, 8'h84, 8'hA0, 8'hA0, 8'hC0, 8'hC0, 8'hC0, 8'hE0, 8'hE0, 8'hE0, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hC4, 8'hC4, 8'h64, 8'hFF},
	{8'hFF, 8'hFF, 8'h84, 8'h84, 8'h84, 8'h84, 8'h84, 8'hA0, 8'hA0, 8'hC0, 8'hC0, 8'hC0, 8'hE0, 8'hE0, 8'hE0, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE4, 8'hE0, 8'hE0, 8'hE4, 8'hE4, 8'hE4, 8'hC4, 8'hC4, 8'hA4, 8'hFF, 8'hFF},
	{8'hFF, 8'hFF, 8'h20, 8'h84, 8'h84, 8'h84, 8'h84, 8'h80, 8'hA0, 8'hA0, 8'hC0, 8'hC0, 8'hC0, 8'hE0, 8'hE0, 8'hE0, 8'hE0, 8'hE0, 8'hE0, 8'hE0, 8'hE0, 8'hE0, 8'hE0, 8'hE0, 8'hE4, 8'hE4, 8'hC4, 8'hC4, 8'hC4, 8'h40, 8'hFF, 8'hFF},
	{8'hFF, 8'hFF, 8'hFF, 8'h64, 8'h84, 8'h84, 8'h84, 8'h84, 8'h80, 8'hA0, 8'hA0, 8'hC0, 8'hC0, 8'hC0, 8'hE0, 8'hE0, 8'hE0, 8'hE0, 8'hE0, 8'hE0, 8'hE0, 8'hE0, 8'hE0, 8'hE4, 8'hC4, 8'hC4, 8'hC4, 8'hC4, 8'h64, 8'hFF, 8'hFF, 8'hFF},
	{8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'h64, 8'h84, 8'h84, 8'h84, 8'h84, 8'h80, 8'hA0, 8'hA0, 8'hC0, 8'hC0, 8'hC0, 8'hC0, 8'hE0, 8'hE0, 8'hE0, 8'hE0, 8'hE0, 8'hE0, 8'hC4, 8'hC4, 8'hC4, 8'hC4, 8'hA4, 8'h84, 8'hFF, 8'hFF, 8'hFF, 8'hFF},
	{8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'h84, 8'h84, 8'h84, 8'h84, 8'h84, 8'h80, 8'hA0, 8'hA0, 8'hC0, 8'hC0, 8'hC0, 8'hC0, 8'hC0, 8'hC0, 8'hC0, 8'hC0, 8'hC4, 8'hC4, 8'hC4, 8'hA4, 8'hA4, 8'h84, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF},
	{8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'h84, 8'h84, 8'h84, 8'h84, 8'h84, 8'h80, 8'hA0, 8'hA0, 8'hC0, 8'hC0, 8'hC0, 8'hC0, 8'hC0, 8'hC0, 8'hC4, 8'hC4, 8'hC4, 8'hA4, 8'hA4, 8'h84, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF},
	{8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'h20, 8'h84, 8'h84, 8'h84, 8'h84, 8'h84, 8'h80, 8'hA0, 8'hA0, 8'hA0, 8'hC0, 8'hC0, 8'hC0, 8'hC4, 8'hC4, 8'hC4, 8'hA4, 8'hA4, 8'h84, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF},
	{8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'h84, 8'h84, 8'h84, 8'h84, 8'h84, 8'h84, 8'hA0, 8'hA0, 8'hA0, 8'hC0, 8'hC4, 8'hA4, 8'hA4, 8'hA4, 8'hA4, 8'h84, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF},
	{8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'h64, 8'h84, 8'h84, 8'h84, 8'h84, 8'h84, 8'hA0, 8'hA4, 8'hA4, 8'hA4, 8'hA4, 8'hA4, 8'hA4, 8'h84, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF},
	{8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'h64, 8'h84, 8'h84, 8'h84, 8'h84, 8'h84, 8'hA4, 8'hA4, 8'hA4, 8'hA4, 8'hA4, 8'h64, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF},
	{8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'h44, 8'h84, 8'h84, 8'h84, 8'h84, 8'h84, 8'h84, 8'h84, 8'h84, 8'h44, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF},
	{8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'h44, 8'h84, 8'h84, 8'h84, 8'h84, 8'h84, 8'h84, 8'h40, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF},
	{8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'h20, 8'h84, 8'h84, 8'h84, 8'h84, 8'h20, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF},
	{8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'h64, 8'h64, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF},
	{8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF, 8'hFF}
};


 always_comb begin
        HeartDrawingRequest = 1'b0;
        RGBhearts = TRANSPARENT_ENCODING; 

        for (int i = 0; i < hearts; i++) begin 
             
                logic [10:0] left_x;
                logic [10:0] left_y;
                logic [10:0] local_x;
                logic [10:0] local_y;

                left_x = OFFSET_X + i * (HEART_WIDTH + HEART_SPACING);
                left_y = OFFSET_Y;

                if ((pixelX >= left_x) && (pixelX < left_x + HEART_WIDTH) &&
                    (pixelY >= left_y) && (pixelY < left_y + HEART_HEIGHT)) begin

                    local_x = pixelX - left_x;   
                    local_y = pixelY - left_y;    
                   
                    if (heart_bitmap[local_y][local_x] != TRANSPARENT_ENCODING) begin
                        HeartDrawingRequest = 1'b1;
                        RGBhearts = heart_bitmap[local_y][local_x];
                    end
                end
            
        end
    end

endmodule

