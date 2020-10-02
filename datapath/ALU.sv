module ALU #(parameter int bW=32)
	(
	input  logic [bW-1:0] in0,
	input  logic [bW-1:0] in1,
	input  logic [2:0] func3, 
	input  logic [6:0] func7,
	input  logic [1:0] op,
	output logic [bW-1:0] res,
	output logic branch
	);

	// Internal signals
	logic [3:0] ALU_op;
	logic [3:0] B_op;
	logic signed [bW-1:0] sin0;
	logic signed [bW-1:0] sin1;

	// Signed inputs
	assign sin0 = in0;
	assign sin1 = in1;

	// Determine what ALU operation to perform for branch instructions 
	always_comb begin
		unique case (func3[2:1])
			00      : B_op = 0100;			// BEQ and BNE 
			10      : B_op = 0010;			// BLT and BGE
			11      : B_op = 0011;			// BLTU and BGEU
			default : B_op = 0000;
		endcase
	end		
	
	// Execute arithmetic or branch type insturctions or simply add
	assign ALU_op = op[0] ? {func7[5],func3} : op[1] ? B_op : 4'd0;
	
	// ALU Operations
	always_comb begin
		unique case (ALU_op)
			0000    : res = in0 + in1;		// ADD
			0001    : res = in0 << in1;	// SLL
			0010    : res = sin0 < sin1;	// SLT (signed inputs)
			0011    : res = in0 < in1; 	// SLTU
			0100    : res = in0 ^ in1;		// XOR
			0101    : res = in0 >> in1; 	// SRL
			0110    : res = in0 | in1; 	// OR
			0111    : res = in0 & in1; 	// AND
			1000    : res = in0 - in1; 	// SUB
			1101    : res = in0 >>> in1; 	// SRA
			default : res = in0 + in1;
		endcase
	end

	// Determine branch signal
	always_comb begin
		priority case (1'b1)	
			!op[1]		  : branch = 1'b0;
			func3 == 3'd0 : branch = ~&res;		// BEQ, NAND reduction
			func3 == 3'd1 : branch = |res;		// BNE, OR reduction
			func3 == 1'b0 : branch = res;			// BLT and BLTU
			func3 == 1'b1 : branch = !res[0];	// BGE and BGEU
			default 	     : branch = 1'b0;
		endcase
	end

endmodule // arithmetic logic unit
