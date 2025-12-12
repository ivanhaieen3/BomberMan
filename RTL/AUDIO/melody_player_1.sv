
module melody_player_1 (
    input  logic       clk,
    input  logic       resetN,
    input  logic       OneSecPulse,

    input  logic       enable_LOSER_1,
    input  logic       enable_EXPLOSION_SOUND_START,
    input  logic       enable_ENDGAME_INTRO_1,
    input  logic       sec_10, // kept for compatibility; not used here

    output logic [3:0] tone,
    output logic       sound_enable,
    output logic       turbo_enable
);

    assign turbo_enable = 1'b1; 

    // ==================== STATE ENUM ====================
    typedef enum logic [7:0] {
        // Core
        IDLE_ST,

        // -------- INTRO (on reset/game start) --------
        INTRO_0, INTRO_1, INTRO_2, INTRO_3, INTRO_REST, INTRO_4, INTRO_5, INTRO_END,

        // -------- WIN FANFARE ------
        WIN_0,  WIN_1,  WIN_2,  WIN_3,
        WIN_4,  WIN_5,  WIN_6,  WIN_7,
        WIN_8,  WIN_9,  WIN_10, WIN_11,
        WIN_12, WIN_13, WIN_END,
        WAIT10_WIN,

        // -------- LOSE JINGLE ---
        LOSER_0, LOSER_1, LOSER_2, LOSER_3,
        LOSER_4, LOSER_5, LOSER_6, LOSER_7,
        LOSER_8, LOSER_9, LOSER_10, LOSER_11,
        LOSER_12, LOSER_13, LOSER_14, LOSER_END,
        WAIT10_LOSE,

        // -------- EXPLOSION ---------------------------
        EXP_0, EXP_1, EXP_2, EXP_3, EXP_4, EXP_5, EXP_6, EXP_7,
        EXP_PAUSE, EXP_RUMBLE, EXP_END

    } st_t;

    st_t SM_PS;
    st_t SM_NS;

    logic [3:0] tone_ps;
    logic [3:0] tone_ns;
    logic       se_ps;
    logic       se_ns;

    assign tone         = tone_ps;
    assign sound_enable = se_ps;

    //LOCAL 10s COUNTER
    logic [7:0] wait_cnt_ps;
    logic [7:0] wait_cnt_ns;

    always_ff @(posedge clk or negedge resetN) begin
        if (!resetN) begin
            SM_PS       <= INTRO_0;
            tone_ps     <= 4'b0000;
            se_ps       <= 1'b0;
            wait_cnt_ps <= 8'd0;
        end
        else begin
            SM_PS       <= SM_NS;
            tone_ps     <= tone_ns;
            se_ps       <= se_ns;
            wait_cnt_ps <= wait_cnt_ns;
        end
    end
	 
	 

    always_comb begin
        // defaults
        SM_NS       = SM_PS;
        tone_ns     = tone_ps;
        se_ns       = se_ps;

        // When not inside WAIT states, keep local counter at 0
        if (SM_PS == WAIT10_WIN || SM_PS == WAIT10_LOSE) begin
            wait_cnt_ns = wait_cnt_ps;
        end
        else begin
            wait_cnt_ns = 8'd0;
        end

        case (SM_PS)

        //================ IDLE =================
        IDLE_ST: begin
            se_ns   = 1'b0;
            tone_ns = 4'b0000;

            // Highest priority: explosion, then win, then lose
            if (enable_EXPLOSION_SOUND_START) begin
                SM_NS = EXP_0;
            end
            else if (enable_ENDGAME_INTRO_1) begin
                SM_NS = WIN_0;
            end
            else if (enable_LOSER_1) begin
                SM_NS = LOSER_0;
            end
            else begin
                SM_NS = IDLE_ST;
            end
        end

        //================ GAME START INTRO =================
        // C6(0000) -> E6(0100) -> G6(0111) -> C7(1100) -> rest -> E6 -> G6 -> end
        INTRO_0: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0000; // C6
            if (OneSecPulse) begin
                SM_NS = INTRO_1;
            end
        end

        INTRO_1: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0100; // E6
            if (OneSecPulse) begin
                SM_NS = INTRO_2;
            end
        end

        INTRO_2: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0111; // G6
            if (OneSecPulse) begin
                SM_NS = INTRO_3;
            end
        end

        INTRO_3: begin
            se_ns   = 1'b1;
            tone_ns = 4'b1100; // C7
            if (OneSecPulse) begin
                SM_NS = INTRO_REST;
            end
        end

        INTRO_REST: begin
            se_ns   = 1'b0;
            if (OneSecPulse) begin
                SM_NS = INTRO_4;
            end
        end

        INTRO_4: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0100; // E6
            if (OneSecPulse) begin
                SM_NS = INTRO_5;
            end
        end

        INTRO_5: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0111; // G6
            if (OneSecPulse) begin
                SM_NS = INTRO_END;
            end
        end

        INTRO_END: begin
            se_ns   = 1'b0;
            tone_ns = 4'b0000;
            SM_NS   = IDLE_ST;
        end

        //================ EXPLOSION =================
        // Descend: C7(1100)->B6(1011)->A#6(1010)->A6(1001)->G#6(1000)->G6(0111)->F#6(0110)->F6(0101)
        // pause, rumble C6(0000)
        EXP_0: begin
            se_ns   = 1'b1;
            tone_ns = 4'b1100;
            if (OneSecPulse) begin
                SM_NS = EXP_1;
            end
        end

        EXP_1: begin
            se_ns   = 1'b1;
            tone_ns = 4'b1011;
            if (OneSecPulse) begin
                SM_NS = EXP_2;
            end
        end

        EXP_2: begin
            se_ns   = 1'b1;
            tone_ns = 4'b1010;
            if (OneSecPulse) begin
                SM_NS = EXP_3;
            end
        end

        EXP_3: begin
            se_ns   = 1'b1;
            tone_ns = 4'b1001;
            if (OneSecPulse) begin
                SM_NS = EXP_4;
            end
        end

        EXP_4: begin
            se_ns   = 1'b1;
            tone_ns = 4'b1000;
            if (OneSecPulse) begin
                SM_NS = EXP_5;
            end
        end

        EXP_5: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0111;
            if (OneSecPulse) begin
                SM_NS = EXP_6;
            end
        end

        EXP_6: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0110;
            if (OneSecPulse) begin
                SM_NS = EXP_7;
            end
        end

        EXP_7: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0101;
            if (OneSecPulse) begin
                SM_NS = EXP_RUMBLE;
            end
        end

        EXP_PAUSE: begin
            se_ns   = 1'b0;
            if (OneSecPulse) begin
                SM_NS = EXP_RUMBLE;
            end
        end

        EXP_RUMBLE: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0000; // C6 
            if (OneSecPulse) begin
                SM_NS = EXP_END;
            end
        end

        EXP_END: begin
            se_ns   = 1'b0;
            tone_ns = 4'b0000;
            SM_NS   = IDLE_ST;
        end

        //================ WIN SEQUENCE  =================
        // A6(1001) F6(0101) D#6(0011) C6(0000) |
        // G6(0111) E6(0100) D6(0010) C6(0000) |
        // F6(0101) D#6(0011) D6(0010) C6(0000) |
        // B6(1011) A#6(1010) 
        WIN_0: begin
            se_ns   = 1'b1;
            tone_ns = 4'b1001; // A6
            if (OneSecPulse) begin
                SM_NS = WIN_1;
            end
        end

        WIN_1: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0101; // F6
            if (OneSecPulse) begin
                SM_NS = WIN_2;
            end
        end

        WIN_2: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0011; // D#6
            if (OneSecPulse) begin
                SM_NS = WIN_3;
            end
        end

        WIN_3: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0000; // C6
            if (OneSecPulse) begin
                SM_NS = WIN_4;
            end
        end

        WIN_4: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0111; // G6
            if (OneSecPulse) begin
                SM_NS = WIN_5;
            end
        end

        WIN_5: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0100; // E6
            if (OneSecPulse) begin
                SM_NS = WIN_6;
            end
        end

        WIN_6: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0010; // D6
            if (OneSecPulse) begin
                SM_NS = WIN_7;
            end
        end

        WIN_7: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0000; // C6
            if (OneSecPulse) begin
                SM_NS = WIN_8;
            end
        end

        WIN_8: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0101; // F6
            if (OneSecPulse) begin
                SM_NS = WIN_9;
            end
        end

        WIN_9: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0011; // D#6
            if (OneSecPulse) begin
                SM_NS = WIN_10;
            end
        end

        WIN_10: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0010; // D6
            if (OneSecPulse) begin
                SM_NS = WIN_11;
            end
        end

        WIN_11: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0000; // C6
            if (OneSecPulse) begin
                SM_NS = WIN_12;
            end
        end

        WIN_12: begin
            se_ns   = 1'b1;
            tone_ns = 4'b1011; // B6
            if (OneSecPulse) begin
                SM_NS = WIN_13;
            end
        end

        WIN_13: begin
            se_ns   = 1'b1;
            tone_ns = 4'b1010; // A#6
            if (OneSecPulse) begin
                SM_NS = WIN_END;
            end
        end

        WIN_END: begin
            se_ns   = 1'b0;
            tone_ns = 4'b0000;
            SM_NS   = WAIT10_WIN;
        end

        WAIT10_WIN: begin
            se_ns   = 1'b0;
            tone_ns = 4'b0000;
            if (sec_10) begin
                wait_cnt_ns = wait_cnt_ps + 8'd1;
                if (wait_cnt_ps == 8'd100) begin
                    SM_NS = IDLE_ST;
                end
            end
        end

        //================ LOSE SEQUENCE =================
        // C6 E6 G6 C7 | G6 C7 G6 C7 |
        // D6 F6 A6 D#7 | A6 B6 D#7 
        LOSER_0: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0000; // C6
            if (OneSecPulse) begin
                SM_NS = LOSER_1;
            end
        end

        LOSER_1: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0100; // E6
            if (OneSecPulse) begin
                SM_NS = LOSER_2;
            end
        end

        LOSER_2: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0111; // G6
            if (OneSecPulse) begin
                SM_NS = LOSER_3;
            end
        end

        LOSER_3: begin
            se_ns   = 1'b1;
            tone_ns = 4'b1100; // C7
            if (OneSecPulse) begin
                SM_NS = LOSER_4;
            end
        end

        LOSER_4: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0111; // G6
            if (OneSecPulse) begin
                SM_NS = LOSER_5;
            end
        end

        LOSER_5: begin
            se_ns   = 1'b1;
            tone_ns = 4'b1100; // C7
            if (OneSecPulse) begin
                SM_NS = LOSER_6;
            end
        end

        LOSER_6: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0111; // G6
            if (OneSecPulse) begin
                SM_NS = LOSER_7;
            end
        end

        LOSER_7: begin
            se_ns   = 1'b1;
            tone_ns = 4'b1100; // C7
            if (OneSecPulse) begin
                SM_NS = LOSER_8;
            end
        end

        LOSER_8: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0010; // D6
            if (OneSecPulse) begin
                SM_NS = LOSER_9;
            end
        end

        LOSER_9: begin
            se_ns   = 1'b1;
            tone_ns = 4'b0101; // F6
            if (OneSecPulse) begin
                SM_NS = LOSER_10;
            end
        end

        LOSER_10: begin
            se_ns   = 1'b1;
            tone_ns = 4'b1001; // A6
            if (OneSecPulse) begin
                SM_NS = LOSER_11;
            end
        end

        LOSER_11: begin
            se_ns   = 1'b1;
            tone_ns = 4'b1110; // D#7
            if (OneSecPulse) begin
                SM_NS = LOSER_12;
            end
        end

        LOSER_12: begin
            se_ns   = 1'b1;
            tone_ns = 4'b1001; // A6
            if (OneSecPulse) begin
                SM_NS = LOSER_13;
            end
        end

        LOSER_13: begin
            se_ns   = 1'b1;
            tone_ns = 4'b1011; // B6
            if (OneSecPulse) begin
                SM_NS = LOSER_14;
            end
        end

        LOSER_14: begin
            se_ns   = 1'b1;
            tone_ns = 4'b1110; // D#7
            if (OneSecPulse) begin
                SM_NS = LOSER_END;
            end
        end

        LOSER_END: begin
            se_ns   = 1'b1;       
            tone_ns = 4'b1100;    // C7
            if (OneSecPulse) begin
                se_ns   = 1'b0;
                tone_ns = 4'b0000;
                SM_NS   = WAIT10_LOSE;
            end
        end

        WAIT10_LOSE: begin
            se_ns   = 1'b0;
            tone_ns = 4'b0000;
            if (sec_10) begin
                wait_cnt_ns = wait_cnt_ps + 8'd1;
                if (wait_cnt_ps == 8'd100) begin
                    SM_NS = IDLE_ST;
                end
            end
        end

        //------------- DEFAULT SAFE -------------
        default: begin
            se_ns   = 1'b0;
            tone_ns = 4'b0000;
            SM_NS   = IDLE_ST;
        end

        endcase
    end

endmodule
