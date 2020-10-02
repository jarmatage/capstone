module regfile #(parameter int bW=32)
	(
	input  logic [4:0] rs1,			// read address 1
	input  logic [4:0] rs2,			// read address 2
	input  logic [4:0] rd,			// write address
	input  logic [bW-1:0] RD,    	// write data
	output logic [bW-1:0] RS1,		// read data 1
	output logic [bW-1:0] RS2,		// read data 2
	input  logic wrt, clk, rst  	// enable write at address "rd"
	);
	
	// Mux to pick the proper outputs
	logic [bW-1:0] q[bW-1:0];
	assign RS1 = q[rs1];
	assign RS2 = q[rs2];

	// Register x0 is always hardwired to 32'b0
	assign q[0] = 0;

	// Generate block that creates the rest of the 32 registers that RISC-V needs
	generate
		genvar i;
		for (i=1; i<bW; i=i+1) begin : gen_regs
			dffr #(bW) f0( .d(RD), .q(q[i]), .r(32'd0), .en(wrt&&(rd==i)), .clk(clk), .rst(rst) );
		end
	endgenerate
	
endmodule // register file