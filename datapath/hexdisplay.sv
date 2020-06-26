module hexdisplay
	( 
	 input logic [3:0] hdigit,
	 input logic en,
	 output logic [6:0] HEX	
	);
	
	always_comb begin
		unique case ({!en,hdigit})  // low enable turns the display off
		5'd0    : HEX = 7'b1000000; // 0
		5'd1    : HEX = 7'b1111001; // 1
		5'd2    : HEX = 7'b0100100; // 2
		5'd3    : HEX = 7'b0110000; // 3
		5'd4    : HEX = 7'b0011001; // 4
		5'd5    : HEX = 7'b0010010; // 5
		5'd6    : HEX = 7'b0000010; // 6
		5'd7    : HEX = 7'b1111000; // 7 
		5'd8    : HEX = 7'b0000000; // 8
		5'd9    : HEX = 7'b0010000; // 9
		5'd10   : HEX = 7'b0001000; // A
		5'd11   : HEX = 7'b0000011; // B
		5'd12   : HEX = 7'b1000110; // C
		5'd13   : HEX = 7'b0100001; // D
		5'd14   : HEX = 7'b0000110; // E
		5'd15   : HEX = 7'b0001110; // F
		default : HEX = 7'b1111111; // off
		endcase
	end
endmodule
