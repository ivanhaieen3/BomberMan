module Controller (
    input  logic        clk,
    input  logic        resetN,
    input  logic        explosion,
    input  logic [4:0]  walls_destroyed,
    input  logic [3:0]  col_count_total,
    input  logic        collission_bomber_ghost,
    input  logic        end_game_timer,

    output logic [7:0]  score_out,
    output logic [1:0]  life_out,
    output logic        enable_LOSER,
    output logic        enable_EXPLOSION_SOUND_START,
    output logic        enable_WINNER
);

    localparam int unsigned LIFE_INIT  = 3;
    localparam int unsigned SCORE_INIT = 0;
    localparam int unsigned WIN_SCORE  = 80;

    typedef enum logic [4:0] {
        IDLE_ST,
        WAIT_FOR_EXPLOSION_END_ST,
        COL_BOMBER_WALL_ST,
        COL_EXPLOSION_WALL_ST,
        LOSER_END_GAME_ST,
        WIN_END_GAME_ST
    } state_t;

    state_t state_ps, state_ns;

    logic [7:0] score_ps, score_ns;

    assign life_out  = (LIFE_INIT - col_count_total) > 0 ? LIFE_INIT - col_count_total : 2'd0;
    assign score_out = score_ps * 8'd10;

   logic init_done;

	always_ff @(posedge clk or negedge resetN) begin
		if (!resetN) begin
			state_ps  <= IDLE_ST;
			score_ps  <= SCORE_INIT[7:0];
			init_done <= 1'b0;
		end else begin
			state_ps  <= state_ns;
			score_ps  <= score_ns;
			init_done <= 1'b1;         // goes high one cycle after reset
		end
	end

    always_comb begin
        state_ns                     = state_ps;
        score_ns                     = score_ps;
        enable_LOSER                 = 1'b0;
        enable_EXPLOSION_SOUND_START = 1'b0;
        enable_WINNER       = 1'b0;

         case (state_ps)
			
		  		//------------
				IDLE_ST: begin
				//------------
					if (init_done) begin
						if ((score_ps* 8'd10) > (WIN_SCORE[7:0] - 8'd1)) begin
							state_ns = WIN_END_GAME_ST;
						end else if ((life_out == 2'd0) || collission_bomber_ghost || end_game_timer) begin
							state_ns = LOSER_END_GAME_ST;
						end else if (explosion) begin
							state_ns = COL_EXPLOSION_WALL_ST;
				end
			end
		end

            //------------
            WAIT_FOR_EXPLOSION_END_ST: begin
            //------------
                if (!explosion)
                    state_ns = IDLE_ST;
                else
                    state_ns = WAIT_FOR_EXPLOSION_END_ST;
            end


            //------------
            COL_EXPLOSION_WALL_ST: begin
            //------------
                enable_EXPLOSION_SOUND_START = 1'b1;
                score_ns = walls_destroyed;
                if (!explosion)
                    state_ns = IDLE_ST;
                else
                    state_ns = WAIT_FOR_EXPLOSION_END_ST;
            end

            //------------
            LOSER_END_GAME_ST: begin
            //------------
				if (!init_done) begin
				 		state_ns = IDLE_ST;
					   enable_LOSER = 1'b0;
					end
					else begin
                enable_LOSER = 1'b1;
                state_ns     = LOSER_END_GAME_ST;
				 end
            end

            //------------
            WIN_END_GAME_ST: begin
            //------------
                enable_WINNER = 1'b1;
                state_ns               = WIN_END_GAME_ST;
            end

            //------------
            default: begin
            //------------
                state_ns = IDLE_ST;
            end
        endcase
    end

endmodule
