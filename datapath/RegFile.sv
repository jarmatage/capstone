module RegFile
  (
	input logic [4:0] rs1, rs2, rd,
	input logic [31:0] d,			// d holds the value for writing to a register 
	input logic wrt, clk, rst,		// wrt enables writing to address "rd" 
	output logic [31:0] RS1, RS2, RD	// 32-bit value stored at address rs1, rs2 and rd
  );

	// Mux to pick the proper outputs
	logic [31:0] q[31:0];
	assign RS1 = q[rs1];
	assign RS2 = q[rs2];  
	assign RD  = q[rf];

	// Register x0 is always hardwired to 32'b0
	assign q[0] = 32'b0;	

	// Generate block that creates the rest of the 32 registers that RISC-V needs
	genvar i;
	generate
		for (i = 1; i < 32; i = i + 1) begin
			flipflop #(32) f1  ( .d(d), .q( q[i] ),  .en( wrt && (rd == i) ),  .clk(clk), .rst(rst) ); 
		end
	endgenerate
	
//	flipflop #(32) f1  ( .d(d), .q( q[1]  ), .en( wrt && (rd == 4'd1 ) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f2  ( .d(d), .q( q[2]  ), .en( wrt && (rd == 4'd2 ) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f3  ( .d(d), .q( q[3]  ), .en( wrt && (rd == 4'd3 ) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f4  ( .d(d), .q( q[4]  ), .en( wrt && (rd == 4'd4 ) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f5  ( .d(d), .q( q[5]  ), .en( wrt && (rd == 4'd5 ) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f6  ( .d(d), .q( q[6]  ), .en( wrt && (rd == 4'd6 ) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f7  ( .d(d), .q( q[7]  ), .en( wrt && (rd == 4'd7 ) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f8  ( .d(d), .q( q[8]  ), .en( wrt && (rd == 4'd8 ) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f9  ( .d(d), .q( q[9]  ), .en( wrt && (rd == 4'd9 ) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f10 ( .d(d), .q( q[10] ), .en( wrt && (rd == 4'd10) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f11 ( .d(d), .q( q[11] ), .en( wrt && (rd == 4'd11) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f12 ( .d(d), .q( q[12] ), .en( wrt && (rd == 4'd12) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f13 ( .d(d), .q( q[13] ), .en( wrt && (rd == 4'd13) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f14 ( .d(d), .q( q[14] ), .en( wrt && (rd == 4'd14) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f15 ( .d(d), .q( q[15] ), .en( wrt && (rd == 4'd15) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f16 ( .d(d), .q( q[16] ), .en( wrt && (rd == 4'd16) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f17 ( .d(d), .q( q[17] ), .en( wrt && (rd == 4'd17) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f18 ( .d(d), .q( q[18] ), .en( wrt && (rd == 4'd18) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f19 ( .d(d), .q( q[19] ), .en( wrt && (rd == 4'd19) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f20 ( .d(d), .q( q[20] ), .en( wrt && (rd == 4'd20) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f21 ( .d(d), .q( q[21] ), .en( wrt && (rd == 4'd21) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f22 ( .d(d), .q( q[22] ), .en( wrt && (rd == 4'd22) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f23 ( .d(d), .q( q[23] ), .en( wrt && (rd == 4'd23) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f24 ( .d(d), .q( q[24] ), .en( wrt && (rd == 4'd24) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f25 ( .d(d), .q( q[25] ), .en( wrt && (rd == 4'd25) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f26 ( .d(d), .q( q[26] ), .en( wrt && (rd == 4'd26) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f27 ( .d(d), .q( q[27] ), .en( wrt && (rd == 4'd27) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f28 ( .d(d), .q( q[28] ), .en( wrt && (rd == 4'd28) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f29 ( .d(d), .q( q[29] ), .en( wrt && (rd == 4'd29) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f30 ( .d(d), .q( q[30] ), .en( wrt && (rd == 4'd30) ), .clk(clk), .rst(rst) ); 
//	flipflop #(32) f31 ( .d(d), .q( q[31] ), .en( wrt && (rd == 4'd31) ), .clk(clk), .rst(rst) ); 

endmodule 
