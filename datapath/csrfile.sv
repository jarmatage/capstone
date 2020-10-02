module csrfile #(parameter int bW=32, csr_cnt)
	(
	input  logic [11:0] addr,		// csr address
	input  logic [bW-1:0] RD,		// read data
	output logic [bW-1:0] WD,		// write data
	input  logic clk, rst, wrt		// enable write at address "rd"
	);

	// Decoded csr address that is wide enough to fit the total number of CSRs
	localparam cW = $clog2(csr_cnt);
	logic [cW-1:0] rd;

	// Case statement that decodes the csr address into an ordered array of values starting from zero	
	always_comb begin
		unique casex (addr)
			// User level
			12'h04? : rd = {4'h0,addr[3:0]};								// user trap handling
			12'h000 : rd = 8'd5;												// ustatus
			12'h004 : rd = 8'd6;												// uie
			12'h005 : rd = 8'd7;												// utvec
			12'hC?? : rd = {1'b0,addr[7],!addr[7],addr[4:0]}; 		// user counters/timers
			// Supervisor level
			12'h10? : rd = {4'h0,addr[3:0]} + 8'd8;					// supervisor trap setup
			12'h14? : rd = {4'h0,addr[3:0]} + 8'd15;					// supervisor trap handling 
			12'h180 : rd = 8'd213;											// satp 
			// Machine level
			12'h30? : rd = {4'h0,addr[3:0]} + 8'd20;					// machine trap setup
			12'h34? : rd = {4'h0,addr[3:0]} + 8'd27;					// machine trap handling 
			12'hB?? : rd = {addr[7],!addr[7],!addr[7],addr[4:0]};	// machine counters/timers
			12'h32? : rd = {4'hA,addr[3:0]};								// machine counter setup 
			12'h33? : rd = {4'hB,addr[3:0]};								// machine counter setup 
			12'h3B? : rd = {4'hC,addr[3:0]};								// pmpaddr registers 
			12'h3A? : rd = {4'hD,addr[3:0]};								// pmpcfg registers
			12'hF14 : rd = {4'hD,addr[3:0]};								// hart id
			default : rd = 8'd5;												// ustatus as default
		endcase
	end

	// Mux to pick the proper output
	logic [bW-1:0] q[csr_cnt-1:0];
	assign WD = q[addr];

	// Generate block that creates all the CSRs
	generate
		genvar i;
		for (i=0; i<csr_cnt; i=i+1) begin : gen_CSRs
			dffr #(bW) f0( .d(WD), .q(q[i]), .r(32'd0), .en(wrt&&(rd==i)), .clk(clk), .rst(rst) );
		end
	endgenerate

endmodule // control and status registers file
