module dffr #(parameter int bW=1) 
	(
	input  logic [bW-1:0] d,	// input value
	input  logic [bW-1:0] r,	// reset value
	output logic [bW-1:0] q,	// output value
	input  logic clk, rst, en	
	);

	always_ff @ (posedge clk or negedge rst) begin
		priority case (1'b1)
			(~rst)  : q <= r;		// Active low reset
			(en)    : q <= d;		// Active high enable
			default : q <= q;		// Default case
		endcase    
	end
	
endmodule // d flipflop with variable reset value