module score_display (
    input  logic [10:0] pixelX,
    input  logic [10:0] pixelY,
    output logic        drawingRequest_score_label,
    output logic [7:0]  RGB_score_label
);
    // 2x scaling (8x8 -> 16x16)
    localparam int SCALE_P2   = 1;                 // 2^1 = 2x scale
    localparam int CHAR_W     = 8 << SCALE_P2;     // 16
    localparam int CHAR_H     = 8 << SCALE_P2;     // 16
    localparam int NUM_CHARS  = 6;                 // "SCORE:"

    // Placement
    localparam [10:0] BOX_RIGHT = 11'd288;
    localparam [10:0] BOX_TOP   = 11'd20;
    localparam [10:0] BOX_WIDTH = NUM_CHARS * CHAR_W;
    localparam [10:0] BOX_LEFT  = BOX_RIGHT - BOX_WIDTH;

    // Colors
    localparam logic [7:0] TRANSPARENT = 8'hFF;    // background/empty
    localparam logic [7:0] BLACK       = 8'h00;    // glyph color

    // Glyphs: S C O R E :
    logic [7:0] bitmap [0:NUM_CHARS-1][0:7];
    initial begin
        // S
        bitmap[0][0]=8'b00111100; bitmap[0][1]=8'b01000010; bitmap[0][2]=8'b01000000; bitmap[0][3]=8'b00111100;
        bitmap[0][4]=8'b00000010; bitmap[0][5]=8'b01000010; bitmap[0][6]=8'b00111100; bitmap[0][7]=8'b00000000;
        // C
        bitmap[1][0]=8'b00111100; bitmap[1][1]=8'b01000010; bitmap[1][2]=8'b10000000; bitmap[1][3]=8'b10000000;
        bitmap[1][4]=8'b10000000; bitmap[1][5]=8'b01000010; bitmap[1][6]=8'b00111100; bitmap[1][7]=8'b00000000;
        // O
        bitmap[2][0]=8'b00111100; bitmap[2][1]=8'b01000010; bitmap[2][2]=8'b10000001; bitmap[2][3]=8'b10000001;
        bitmap[2][4]=8'b10000001; bitmap[2][5]=8'b01000010; bitmap[2][6]=8'b00111100; bitmap[2][7]=8'b00000000;
        // R
        bitmap[3][0]=8'b01111100; bitmap[3][1]=8'b01000010; bitmap[3][2]=8'b01000010; bitmap[3][3]=8'b01111100;
        bitmap[3][4]=8'b01001000; bitmap[3][5]=8'b01000100; bitmap[3][6]=8'b01000010; bitmap[3][7]=8'b00000000;
        // E
        bitmap[4][0]=8'b01111110; bitmap[4][1]=8'b01000000; bitmap[4][2]=8'b01000000; bitmap[4][3]=8'b01111100;
        bitmap[4][4]=8'b01000000; bitmap[4][5]=8'b01000000; bitmap[4][6]=8'b01111110; bitmap[4][7]=8'b00000000;
        // :
        bitmap[5][0]=8'b00000000; bitmap[5][1]=8'b00011000; bitmap[5][2]=8'b00011000; bitmap[5][3]=8'b00000000;
        bitmap[5][4]=8'b00000000; bitmap[5][5]=8'b00011000; bitmap[5][6]=8'b00011000; bitmap[5][7]=8'b00000000;
    end

    always_comb begin
        // Defaults: transparent, no draw
        drawingRequest_score_label = 1'b0;
        RGB_score_label            = TRANSPARENT;

        if ( (pixelX >= BOX_LEFT) && (pixelX < BOX_RIGHT) &&
             (pixelY >= BOX_TOP ) && (pixelY < (BOX_TOP + CHAR_H)) ) begin

            // local positions (declare, then assign for Quartus)
            logic [10:0] lx;
            logic [10:0] ly;
            logic [2:0]  char_x;
            logic [2:0]  bit_x;
            logic [2:0]  bit_y;

            lx = pixelX - BOX_LEFT;
            ly = pixelY - BOX_TOP;

            // 2x scale mapping
            char_x = lx >> (3 + SCALE_P2);        // /16
            bit_x  = (lx >> SCALE_P2) & 3'b111;   // 0..7
            bit_y  = (ly >> SCALE_P2);            // 0..7

            if (char_x < NUM_CHARS && bit_y < 8) begin
                // Draw only on glyph pixels; else remain transparent
                if (bitmap[char_x][bit_y][7 - bit_x]) begin
                    drawingRequest_score_label = 1'b1;
                    RGB_score_label            = BLACK;
                end
            end
        end
    end
endmodule
