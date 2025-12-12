module score_value (
    input  logic [10:0] pixelX,
    input  logic [10:0] pixelY,
    input  logic [7:0]  score,
    output logic        drawingRequest,
    output logic [7:0]  RGBout
);
    localparam int SCALE       = 2;          // 2x (16x16 per digit)
    localparam int CHAR_WIDTH  = 8;
    localparam int CHAR_HEIGHT = 8;

    localparam int LABEL_RIGHT = 288;
    localparam int TOP         = 20;
    localparam int GAP         = 8;

    // Start of numeric score (to the right of the label)
    localparam int VALUE_LEFT  = LABEL_RIGHT + GAP;

    // Per-digit cell sizes/starts (left→right: hundreds, tens, ones)
    localparam int CELL_W = CHAR_WIDTH * SCALE;   // 16
    localparam int CELL_H = CHAR_HEIGHT * SCALE;  // 16

    localparam int HUND_LEFT = VALUE_LEFT;
    localparam int TENS_LEFT = VALUE_LEFT + CELL_W;
    localparam int ONES_LEFT = VALUE_LEFT + 2*CELL_W;

    // colors
    localparam logic [7:0] COLOR  = 8'h00;  // black
    localparam logic [7:0] TRANS  = 8'hFF;  // transparent

    // 8x8 digit ROM
    logic [7:0] digit_bitmap [0:9][0:7];
    initial begin
        digit_bitmap[0] = '{8'b00111100,8'b01100110,8'b11000011,8'b11000011,8'b11000011,8'b11000011,8'b01100110,8'b00111100};
        digit_bitmap[1] = '{8'b00011000,8'b00111000,8'b00011000,8'b00011000,8'b00011000,8'b00011000,8'b00111100,8'b00000000};
        digit_bitmap[2] = '{8'b00111100,8'b01100110,8'b00000110,8'b00001100,8'b00110000,8'b01100000,8'b01111110,8'b00000000};
        digit_bitmap[3] = '{8'b00111100,8'b01100110,8'b00000110,8'b00011100,8'b00000110,8'b01100110,8'b00111100,8'b00000000};
        digit_bitmap[4] = '{8'b00001100,8'b00011100,8'b00101100,8'b01001100,8'b01111110,8'b00001100,8'b00011110,8'b00000000};
        digit_bitmap[5] = '{8'b01111110,8'b01100000,8'b01111100,8'b00000110,8'b00000110,8'b01100110,8'b00111100,8'b00000000};
        digit_bitmap[6] = '{8'b00111100,8'b01100110,8'b01100000,8'b01111100,8'b01100110,8'b01100110,8'b00111100,8'b00000000};
        digit_bitmap[7] = '{8'b01111110,8'b00000110,8'b00001100,8'b00011000,8'b00110000,8'b00110000,8'b00110000,8'b00000000};
        digit_bitmap[8] = '{8'b00111100,8'b01100110,8'b01100110,8'b00111100,8'b01100110,8'b01100110,8'b00111100,8'b00000000};
        digit_bitmap[9] = '{8'b00111100,8'b01100110,8'b01100110,8'b00111110,8'b00000110,8'b01100110,8'b00111100,8'b00000000};
    end

    // decimal split
    logic [3:0] hundreds, tens, ones;
    always_comb begin
        hundreds = score / 100;
        tens     = (score % 100) / 10;
        ones     = score % 10;
    end

    // local coords inside the 8x8 glyph (after scaling)
    logic [3:0] localY;
    logic [3:0] localX;

    always_comb begin
        drawingRequest = 1'b0;
        RGBout         = TRANS;
        localY         = (pixelY - TOP) / SCALE;
        localX         = 4'd0;

        // draw only in the 16-pixel tall band aligned with the label
        if (pixelY >= TOP && pixelY < TOP + CELL_H) begin

            // hundreds (leftmost)
            if (pixelX >= HUND_LEFT && pixelX < HUND_LEFT + CELL_W) begin
                localX = (pixelX - HUND_LEFT) / SCALE;
                if (digit_bitmap[hundreds][localY][7 - localX]) begin
                    drawingRequest = 1'b1;
                end
            end
            // tens (middle)
            else if (pixelX >= TENS_LEFT && pixelX < TENS_LEFT + CELL_W) begin
                localX = (pixelX - TENS_LEFT) / SCALE;
                if (digit_bitmap[tens][localY][7 - localX]) begin
                    drawingRequest = 1'b1;
                end
            end
            // ones (rightmost)
            else if (pixelX >= ONES_LEFT && pixelX < ONES_LEFT + CELL_W) begin
                localX = (pixelX - ONES_LEFT) / SCALE;
                if (digit_bitmap[ones][localY][7 - localX]) begin
                    drawingRequest = 1'b1;
                end
            end
        end

        if (drawingRequest) RGBout = COLOR;  // paint pixel; otherwise stays transparent
    end
endmodule
