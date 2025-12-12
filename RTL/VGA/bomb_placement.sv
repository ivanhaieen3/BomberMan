module bomb_placement (
    input  logic clk,
    input  logic resetN,
    input  logic keyIsPressed,
    input  logic one_sec_pulse,
	 input  logic one_sec_pulse_explosion,
	 input logic one_sec_pulse_explosion_mine,
	 input logic collision_bomber_mine,
    output logic bombIsPlaced,
    output logic explosion,
	 output logic bomb
	 
);

    logic key_ff0, key_ff1, key_prev;

    always_ff @(posedge clk or negedge resetN) begin
        if (!resetN) begin
            key_ff0  <= 1'b0;
            key_ff1  <= 1'b0;
            key_prev <= 1'b0;
        end
		  else begin
            key_ff0  <= keyIsPressed;
            key_ff1  <= key_ff0;
            key_prev <= key_ff1;
        end
    end

    typedef enum logic [2:0] { S_IDLE, S_WAIT_1SEC ,S_WAIT , S_WAIT2} state_t;
    state_t st;

    always_ff @(posedge clk or negedge resetN) begin
        if (!resetN) begin
            st           <= S_IDLE;
            bombIsPlaced <= 1'b0;
            explosion    <= 1'b0;
			   bomb         <= 1'b0;
        end
		  else begin
            bombIsPlaced <= 1'b0;
            explosion    <= 1'b0;
		      bomb         <= 1'b0;


             case (st)
//				    --------
                S_IDLE: 
//					 --------
					 begin
                    if (collision_bomber_mine) begin
                        st <= S_WAIT2; 
                     end								
                    if (key_ff1 && !key_prev) begin
                        st  <= S_WAIT_1SEC;
                    end
                end
//					 --------
                S_WAIT_1SEC:
//              --------					
					begin
                    bombIsPlaced <= 1'b1;
                    bomb <= 1'b1;
						   if (one_sec_pulse ) begin
                        st <= S_WAIT;
                    end
						  else if (key_ff1 && !key_prev) begin
                        st <= S_WAIT_1SEC;             
                    end 
                end
//              --------
                S_WAIT:
//              --------					
					begin
                    explosion <= 1'b1;  
                    bomb <= 1'b1;
						  
                    if (one_sec_pulse_explosion) begin
						      bomb <= 1'b0;
                        st <= S_IDLE;              
                    end 
						 
						  else if (key_ff1 && !key_prev) begin
                        st <= S_WAIT_1SEC;             
                    end 
                end
//              --------
                S_WAIT2:
//              --------
                begin
					   explosion <= 1'b1;   
                   if (one_sec_pulse_explosion_mine) 
                    st <= S_IDLE; 
					 end
            endcase
        end
    end

endmodule
