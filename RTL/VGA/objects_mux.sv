
// (c) Technion IIT, Department of Electrical Engineering 2025 
//-- Alex Grinshpun Apr 2017
//-- Dudy Nov 13 2017
// SystemVerilog version Alex Grinshpun May 2018
// coding convention dudy December 2018

//-- Eyal Lev 31 Jan 2021

module	objects_mux	(	
					input		logic	clk,
					input		logic	resetN,
					input		logic	smileyDrawingRequest, 
					input		logic	[7:0] smileyRGB, 
					input		logic	[7:0] matrix32,
					input		logic	stoneWallDrawingRequest,
					input		logic	grassDrawingRequest, 
					input		logic	WallChange1DrawingRequest, 
					input		logic	WallChange2DrawingRequest, 
				   input 	logic	[7:0] RGB_MIF,
					input		logic	bombDrawingRequest, 
				   input 	logic	[7:0] bombRGB,
					input		logic	explosionDrawingRequest,
					input		logic	HeartsDrawingRequest,
					input 	logic	[7:0] RGBhearts,
					input    logic ghostDrawingRequest,
					input    logic [7:0] RGB_ghost,
					input    logic mineDrawingRequest,
               input    logic timerDrawingRequest,
					input    logic [7:0] RGBtimer,
					input    logic score_labelDrawingRequest,
					input    logic [7:0] RGB_score_label,
					input    logic score_valueDrawingRequest,
					input    logic [7:0] RGB_score_value,
					input    logic win,
               input    logic lose,					
					input    logic winDrawingRequest,
					input    logic [7:0] RGB_win,
					input    logic loseDrawingRequest,
					input    logic [7:0] RGB_lose,
					



					
			  
				   output	logic	[7:0] RGBOut
);

always_ff@(posedge clk or negedge resetN)
begin
	if(!resetN) begin
			RGBOut	<= 8'b0;
	end
	
	else begin
 if (win || lose ) begin
 		 if (timerDrawingRequest == 1'b1 )
			RGBOut <= RGBtimer;
		else if (score_labelDrawingRequest == 1'b1 )
			RGBOut <= RGB_score_label;
		else if (score_valueDrawingRequest == 1'b1 )
			RGBOut <= RGB_score_value;		
		else if (HeartsDrawingRequest == 1'b1 )
		   RGBOut <= RGBhearts; 
		else if (winDrawingRequest == 1'b1 )
			RGBOut <= RGB_win;		
		else if (loseDrawingRequest == 1'b1 )
			RGBOut <= RGB_lose;	
			else
         RGBOut <= RGB_MIF;
 end
	else begin
		 if (bombDrawingRequest == 1'b1 )   
			RGBOut <= bombRGB;
		else if (smileyDrawingRequest == 1'b1 )   
			RGBOut <= smileyRGB; 
		else if (ghostDrawingRequest == 1'b1 )   
			RGBOut <= RGB_ghost;
		else if (mineDrawingRequest == 1'b1 )
		  	RGBOut <= matrix32;     
		else if (stoneWallDrawingRequest == 1'b1 )   
        	RGBOut <= matrix32;
		else if (grassDrawingRequest == 1'b1 )   
        	RGBOut <= matrix32;
		else if (WallChange1DrawingRequest == 1'b1 )   
        	RGBOut <= matrix32;
		else if (WallChange2DrawingRequest == 1'b1 )   
        	RGBOut <= matrix32;
		else if (explosionDrawingRequest == 1'b1 )   
			RGBOut <= matrix32;
		else if (timerDrawingRequest == 1'b1 )
			RGBOut <= RGBtimer;
		else if (score_labelDrawingRequest == 1'b1 )
			RGBOut <= RGB_score_label;
		else if (score_valueDrawingRequest == 1'b1 )
			RGBOut <= RGB_score_value;		
		else if (HeartsDrawingRequest == 1'b1 )
		   RGBOut <= RGBhearts; 
		else if (winDrawingRequest == 1'b1 )
			RGBOut <= RGB_win;		
		else if (loseDrawingRequest == 1'b1 )
			RGBOut <= RGB_lose;	
			else
         RGBOut <= RGB_MIF;

end	
	


		end
  end
endmodule


