module win_display (
    input  logic [10:0] pixelX,
    input  logic [10:0] pixelY,
    input  logic        win,
    output logic        drawingRequest_win,
    output logic [7:0]  RGB_win
);

    localparam [10:0] BOX_LEFT    = 11'd160;   
    localparam [10:0] BOX_TOP     = 11'd150;
    localparam [10:0] SCALE       = 11'd5;
    localparam [10:0] CHAR_W      = 8 * SCALE;
    localparam [10:0] CHAR_H      = 8 * SCALE;

    localparam int NUM_CHARS = 7;
    localparam [10:0] BOX_WIDTH = NUM_CHARS * CHAR_W;

    logic [7:0] bitmap [0:NUM_CHARS-1][0:7];
    initial begin
        // Y
        bitmap[0][0] = 8'b10000001;
        bitmap[0][1] = 8'b01000010;
        bitmap[0][2] = 8'b00100100;
        bitmap[0][3] = 8'b00011000;
        bitmap[0][4] = 8'b00011000;
        bitmap[0][5] = 8'b00011000;
        bitmap[0][6] = 8'b00011000;
        bitmap[0][7] = 8'b00011000;

        // O
        bitmap[1][0] = 8'b00111100;
        bitmap[1][1] = 8'b01000010;
        bitmap[1][2] = 8'b10000001;
        bitmap[1][3] = 8'b10000001;
        bitmap[1][4] = 8'b10000001;
        bitmap[1][5] = 8'b01000010;
        bitmap[1][6] = 8'b00111100;
        bitmap[1][7] = 8'b00000000;

        // U
        bitmap[2][0] = 8'b10000001;
        bitmap[2][1] = 8'b10000001;
        bitmap[2][2] = 8'b10000001;
        bitmap[2][3] = 8'b10000001;
        bitmap[2][4] = 8'b10000001;
        bitmap[2][5] = 8'b10000001;
        bitmap[2][6] = 8'b01000010;
        bitmap[2][7] = 8'b00111100;

        // space
        bitmap[3][0] = 8'b00000000;
        bitmap[3][1] = 8'b00000000;
        bitmap[3][2] = 8'b00000000;
        bitmap[3][3] = 8'b00000000;
        bitmap[3][4] = 8'b00000000;
        bitmap[3][5] = 8'b00000000;
        bitmap[3][6] = 8'b00000000;
        bitmap[3][7] = 8'b00000000;

        // W 
        bitmap[4][0] = 8'b10000001;
        bitmap[4][1] = 8'b10000001;
        bitmap[4][2] = 8'b10000001;
        bitmap[4][3] = 8'b10000001;
        bitmap[4][4] = 8'b10011001;
        bitmap[4][5] = 8'b10011001;
        bitmap[4][6] = 8'b01000010;
        bitmap[4][7] = 8'b01000010;

        // I
        bitmap[5][0] = 8'b01111110;
        bitmap[5][1] = 8'b00011000;
        bitmap[5][2] = 8'b00011000;
        bitmap[5][3] = 8'b00011000;
        bitmap[5][4] = 8'b00011000;
        bitmap[5][5] = 8'b00011000;
        bitmap[5][6] = 8'b00011000;
        bitmap[5][7] = 8'b01111110;

        // N
        bitmap[6][0] = 8'b10000001;
        bitmap[6][1] = 8'b11000001;
        bitmap[6][2] = 8'b10100001;
        bitmap[6][3] = 8'b10010001;
        bitmap[6][4] = 8'b10001001;
        bitmap[6][5] = 8'b10000101;
        bitmap[6][6] = 8'b10000011;
        bitmap[6][7] = 8'b10000001;
    end

    always_comb begin
        drawingRequest_win = 1'b0;
        RGB_win            = 8'hFF;  // transparent by default

        if ( win &&
             (pixelX >= BOX_LEFT) && (pixelX < (BOX_LEFT + BOX_WIDTH)) &&
             (pixelY >= BOX_TOP)  && (pixelY < (BOX_TOP + CHAR_H)) ) begin

            logic [3:0] glyph_x;  // 0..6
            logic [3:0] bit_x;    // 0..7
            logic [3:0] bit_y;    // 0..7
            logic [10:0] lx, ly;

            lx = pixelX - BOX_LEFT;
            ly = pixelY - BOX_TOP;

            glyph_x = lx / CHAR_W;             // which character
            bit_x   = (lx % CHAR_W) / SCALE;   // which column in 8x8
            bit_y   = ly / SCALE;              // which row in 8x8

            if (bitmap[glyph_x][bit_y][7 - bit_x]) begin
                drawingRequest_win = 1'b1;
                RGB_win            = 8'h1C;    // green (draw pixel)
            end else begin
                drawingRequest_win = 1'b0;
                RGB_win            = 8'hFF;    // transparent
            end
        end
    end
endmodule
