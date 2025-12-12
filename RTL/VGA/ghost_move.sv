// (c) Technion IIT, Department of Electrical Engineering 2023 
//-- Alex Grinshpun Apr 2017
//-- Dudy Nov 13 2017
// SystemVerilog version Alex Grinshpun May 2018
// coding convention dudy December 2018
// updated Eyal Lev April 2023
// updated to state machine Dudy March 2023 

module ghost_move (	
  input  logic clk,
  input  logic resetN,
  input  logic startOfFrame,  // short pulse every start of frame 30Hz 
  input  logic collision,  
  input  logic [3:0] HitEdgeCode,
  input  logic [2:0] random,

  output logic signed [10:0] topLeftX, // output the top left corner 
  output logic signed [10:0] topLeftY  // can be negative , if the object is partliy outside 
);

// a module used to generate the  ball trajectory.  
parameter int INITIAL_X = 256;
parameter int INITIAL_Y = 256;

parameter int INITIAL_Y_SPEED = 40;
parameter int INITIAL_X_SPEED = 40;

const int  FIXED_POINT_MULTIPLIER = 64; // note it must be 2^n 
// FIXED_POINT_MULTIPLIER is used to enable working with integers in high resolution so that 
// we do all calculations with topLeftX_FixedPoint to get a resolution of 1/64 pixel in calcuatuions,
// we devide at the end by FIXED_POINT_MULTIPLIER which must be 2^n, to return to the initial proportions

// movement limits 

const int	x_FRAME_LEFT	=	0; 
const int	x_FRAME_RIGHT	=	1000* FIXED_POINT_MULTIPLIER; 
const int	y_FRAME_TOP		=	0;
const int	y_FRAME_BOTTOM	=	1000 * FIXED_POINT_MULTIPLIER; //- OBJECT_HIGHT_Y

enum logic [2:0] { IDLE_ST,        // initial state
                   MOVE_ST,        // moving no colision  	
                   POSITION_CHANGE_Y_ST, 
                   POSITION_LIMITS_ST //check if inside the frame  
                 } SM_PS, SM_NS ;

int Yspeed_PS,  Yspeed_NS; 
int Xspeed_PS,  Xspeed_NS;
int Xposition_PS, Xposition_NS; //position   
int Yposition_PS, Yposition_NS;  

// new: latch random on collision edge & detect edge once
logic        collision_d, collision_edge;
logic [2:0]  rand3;

//--------- sync
always_ff @(posedge clk or negedge resetN)
begin : fsm_sync_proc
  if (resetN == 1'b0) begin 
    SM_PS        <= IDLE_ST ;  
    Yspeed_PS    <= INITIAL_Y_SPEED ; 
    Xspeed_PS    <= INITIAL_X_SPEED ; 
    Xposition_PS <= INITIAL_X  ; 
    Yposition_PS <= INITIAL_Y  ; 

    collision_d  <= 1'b0;
    rand3        <= 3'b000;
  end 	
  else begin 
    SM_PS        <= SM_NS ;
    Yspeed_PS    <= Yspeed_NS ; 
    Xspeed_PS    <= Xspeed_NS ; 
    Xposition_PS <= Xposition_NS ; 
    Yposition_PS <= Yposition_NS ; 

    // edge detect + latch random once per collision
    collision_d <= collision;
    if (collision && !collision_d)
      rand3 <= random;
  end  
end // end fsm_sync

assign collision_edge = collision && !collision_d;

///-----------------
always_comb 
begin
  // set default values 
  SM_NS        = SM_PS; 
  Yspeed_NS    = Yspeed_PS; 
  Xspeed_NS    = Xspeed_PS; 
  Xposition_NS = Xposition_PS; 
  Yposition_NS = Yposition_PS; 

  case (SM_PS)
    //------------
    IDLE_ST: begin
    //------------
      Yspeed_NS     = INITIAL_Y_SPEED; 
      Xspeed_NS     = INITIAL_X_SPEED; 
      Xposition_NS  = INITIAL_X * FIXED_POINT_MULTIPLIER; 
      Yposition_NS  = INITIAL_Y * FIXED_POINT_MULTIPLIER; 

      if (startOfFrame || collision_edge) 
        SM_NS = MOVE_ST ;
    end
	
    //------------
    MOVE_ST:  begin     // moving no colision 
    //------------
      if (collision_edge) begin  // any collision detected (edge)
        // hit top border of brick  
		  if (HitEdgeCode == 4'h3)
		    begin
		       Yspeed_NS = 0 ; 
				 Xspeed_NS = 0 ;
				 Yposition_NS = Yposition_PS - 64;
				 Xposition_NS = Xposition_PS - 64;
				 Yspeed_NS = -INITIAL_Y_SPEED ;
		    end
		  //top 
       else if (HitEdgeCode[2] == 1) begin
          if (Yspeed_PS < 0) 
            Yspeed_NS = 0 ; 
          Yposition_NS = Yposition_PS + 64; // push out 1px

          if (rand3==3'b011 || rand3==3'b100) // down 
            Yspeed_NS =  INITIAL_Y_SPEED ;		
          if (rand3==3'b000 || rand3==3'b111 || rand3==3'b110) // right 
            Xspeed_NS =  INITIAL_X_SPEED ;			
          if (rand3==3'b010 || rand3==3'b101 || rand3==3'b001) // left 	
            Xspeed_NS = -INITIAL_X_SPEED ;
        end
					
        // hit bottom border of brick  
        else if (HitEdgeCode[0] == 1) begin
          if (Yspeed_PS > 0)
            Yspeed_NS = 0 ; 
          Yposition_NS = Yposition_PS - 64; // push out 1px

          if (rand3==3'b001 || rand3==3'b110) // up 
            Yspeed_NS = -INITIAL_Y_SPEED ;
          if (rand3==3'b000 || rand3==3'b111 || rand3==3'b100) // right 
            Xspeed_NS =  INITIAL_X_SPEED ;			
          if (rand3==3'b010 || rand3==3'b101 || rand3==3'b011) // left 	
            Xspeed_NS = -INITIAL_X_SPEED ;
        end
		  if (HitEdgeCode == 4'h3)
		    begin
		       Yspeed_NS = 0 ; 
				 Xspeed_NS = 0 ;
				 Yposition_NS = Yposition_PS - 64;
				 Xposition_NS = Xposition_PS - 64;
				 Yspeed_NS = -INITIAL_Y_SPEED ;
		    end
						
        // hit left border of brick  
        else if (HitEdgeCode[3] == 1) begin
          if (Xspeed_PS < 0)
            Xspeed_NS = 0 ; // stop left
          Xposition_NS = Xposition_PS + 64; // push out 1px
								
          if (rand3==3'b001 || rand3==3'b110 || rand3==3'b010) // up 
            Yspeed_NS = -INITIAL_Y_SPEED ;			
          if (rand3==3'b011 || rand3==3'b100 || rand3==3'b101) // down 
            Yspeed_NS =  INITIAL_Y_SPEED ;		
          if (rand3==3'b000 || rand3==3'b111) // right 
            Xspeed_NS =  INITIAL_X_SPEED ;	
        end
						
        // hit right border of brick  
        else if (HitEdgeCode[1] == 1) begin
          if (Xspeed_PS > 0)
            Xspeed_NS = 0 ;  // stop right
          Xposition_NS = Xposition_PS - 64; // push out 1px

          if (rand3==3'b001 || rand3==3'b110 || rand3==3'b111) // up 
            Yspeed_NS = -INITIAL_Y_SPEED ;			
          if (rand3==3'b011 || rand3==3'b100 || rand3==3'b000) // down 
            Yspeed_NS =  INITIAL_Y_SPEED ;
          if (rand3==3'b010 || rand3==3'b101) // left 
            Xspeed_NS = -INITIAL_X_SPEED ;		
        end
      end
			 
      if (startOfFrame) 
        SM_NS = POSITION_CHANGE_Y_ST ;		
    end

    //------------------------
    POSITION_CHANGE_Y_ST : begin  // position interpolate 
    //------------------------
      Xposition_NS = Xposition_PS + Xspeed_PS;			 
      Yposition_NS = Yposition_PS + Yspeed_PS;			 
      SM_NS = POSITION_LIMITS_ST;
    end	
		
    //------------------------
    POSITION_LIMITS_ST : begin  //check if still inside the frame 
    //------------------------
      if (Yposition_PS < y_FRAME_TOP) begin  
        Yposition_NS = y_FRAME_TOP; 
        if (Yspeed_PS < 0)
          Yspeed_NS = 0 - Yspeed_PS ; // change direction 
      end 
	
     else if (Yposition_PS > y_FRAME_BOTTOM) begin  
        Yposition_NS = y_FRAME_BOTTOM; 
        if (Yspeed_PS > 0)
          Yspeed_NS = 0 - Yspeed_PS ; // change direction 
      end 

      else if (Xposition_PS < x_FRAME_LEFT) begin  
        Xposition_NS = x_FRAME_LEFT; 
        if (Xspeed_PS < 0)
          Xspeed_NS = 0 - Xspeed_PS ; // change direction 
      end 
	
      else if (Xposition_PS > x_FRAME_RIGHT) begin  
        Xposition_NS = x_FRAME_RIGHT; 
        if (Xspeed_PS > 0)
          Xspeed_NS = 0 - Xspeed_PS ; // change direction 
      end 

      SM_NS = MOVE_ST ; 
    end
  endcase  // case 
end		

// return from FIXED point  trunc back to frame size parameters 
assign topLeftX = Xposition_PS / FIXED_POINT_MULTIPLIER ;   // note it must be 2^n 
assign topLeftY = Yposition_PS / FIXED_POINT_MULTIPLIER ;    

endmodule
