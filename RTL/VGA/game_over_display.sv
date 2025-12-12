module game_over_display (
    input logic [10:0] pixelX,
    input logic [10:0] pixelY,
    input logic game_over,
    output logic drawingRequest_gameOver,
    output logic [7:0] RGB_gameOver
);

    localparam [10:0] BOX_LEFT = 150;  
    localparam [10:0] BOX_TOP = 120;
    localparam [10:0] CHAR_WIDTH = 8 * 5;   
    localparam [10:0] CHAR_HEIGHT = 8 * 5;
    localparam [10:0] BOX_WIDTH = CHAR_WIDTH * 9;

    logic [7:0] bitmap [0:8][0:7];

    initial begin
        // G
        bitmap[0][0] = 8'b00111100;
        bitmap[0][1] = 8'b01000010;
        bitmap[0][2] = 8'b01000000;
        bitmap[0][3] = 8'b01001110;
        bitmap[0][4] = 8'b01000010;
        bitmap[0][5] = 8'b01000010;
        bitmap[0][6] = 8'b01000010;
        bitmap[0][7] = 8'b00111100;

        // A
        bitmap[1][0] = 8'b00011000;
        bitmap[1][1] = 8'b00100100;
        bitmap[1][2] = 8'b01000010;
        bitmap[1][3] = 8'b01000010;
        bitmap[1][4] = 8'b01111110;
        bitmap[1][5] = 8'b01000010;
        bitmap[1][6] = 8'b01000010;
        bitmap[1][7] = 8'b01000010;

        // M
        bitmap[2][0] = 8'b01000010;
        bitmap[2][1] = 8'b01100110;
        bitmap[2][2] = 8'b01011010;
        bitmap[2][3] = 8'b01000010;
        bitmap[2][4] = 8'b01000010;
        bitmap[2][5] = 8'b01000010;
        bitmap[2][6] = 8'b01000010;
        bitmap[2][7] = 8'b01000010;

        // E
        bitmap[3][0] = 8'b01111110;
        bitmap[3][1] = 8'b01000000;
        bitmap[3][2] = 8'b01000000;
        bitmap[3][3] = 8'b01111100;
        bitmap[3][4] = 8'b01000000;
        bitmap[3][5] = 8'b01000000;
        bitmap[3][6] = 8'b01000000;
        bitmap[3][7] = 8'b01111110;

        // רווח
        bitmap[4][0] = 8'b00000000;
        bitmap[4][1] = 8'b00000000;
        bitmap[4][2] = 8'b00000000;
        bitmap[4][3] = 8'b00000000;
        bitmap[4][4] = 8'b00000000;
        bitmap[4][5] = 8'b00000000;
        bitmap[4][6] = 8'b00000000;
        bitmap[4][7] = 8'b00000000;

        // O
        bitmap[5][0] = 8'b00111100;
        bitmap[5][1] = 8'b01000010;
        bitmap[5][2] = 8'b01000010;
        bitmap[5][3] = 8'b01000010;
        bitmap[5][4] = 8'b01000010;
        bitmap[5][5] = 8'b01000010;
        bitmap[5][6] = 8'b01000010;
        bitmap[5][7] = 8'b00111100;

        // V
        bitmap[6][0] = 8'b01000010;
        bitmap[6][1] = 8'b01000010;
        bitmap[6][2] = 8'b01000010;
        bitmap[6][3] = 8'b01000010;
        bitmap[6][4] = 8'b01000010;
        bitmap[6][5] = 8'b00100100;
        bitmap[6][6] = 8'b00011000;
        bitmap[6][7] = 8'b00011000;

        // E
        bitmap[7][0] = 8'b01111110;
        bitmap[7][1] = 8'b01000000;
        bitmap[7][2] = 8'b01000000;
        bitmap[7][3] = 8'b01111100;
        bitmap[7][4] = 8'b01000000;
        bitmap[7][5] = 8'b01000000;
        bitmap[7][6] = 8'b01000000;
        bitmap[7][7] = 8'b01111110;

        // R
        bitmap[8][0] = 8'b01111100;
        bitmap[8][1] = 8'b01000010;
        bitmap[8][2] = 8'b01000010;
        bitmap[8][3] = 8'b01111100;
        bitmap[8][4] = 8'b01001000;
        bitmap[8][5] = 8'b01000100;
        bitmap[8][6] = 8'b01000010;
        bitmap[8][7] = 8'b01000010;
    end
localparam int SCALE = 5;
localparam [7:0] TRANSPARENT = 8'hFF;
localparam [7:0] RED = 8'hE0;

always_comb begin
  drawingRequest_gameOver = 1'b0;
  RGB_gameOver            = TRANSPARENT;

  if (game_over &&
      pixelX >= BOX_LEFT && pixelX < (BOX_LEFT + BOX_WIDTH) &&
      pixelY >= BOX_TOP  && pixelY < (BOX_TOP + (8*SCALE))) begin

    logic [3:0] char_x;     // 0..8
    logic [2:0] bit_y;      // 0..7
    logic [2:0] bit_x;      // 0..7

    char_x = (pixelX - BOX_LEFT) / (8 * SCALE);
    bit_y  = (pixelY - BOX_TOP ) / SCALE;
    bit_x  = ((pixelX - BOX_LEFT) % (8 * SCALE)) / SCALE;
			if (bitmap[char_x][bit_y][7 - bit_x]) begin
				drawingRequest_gameOver = 1'b1;
				RGB_gameOver            = 8'hE0; // red pixel
			end else begin
				drawingRequest_gameOver = 1'b0;
				RGB_gameOver            = 8'hFF; // transparent pixel
		end
  end
end

	 
endmodule	 
	 