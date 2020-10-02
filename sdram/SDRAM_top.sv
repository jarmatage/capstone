module SDRAM_top #(parameter int bW=32)
	(
	input  logic [bW-1:0] WD,	// Write data
	output logic [bW-1:0] RD,	// Read data
	input  logic [mW-1:0] addr,	// Memory address
	input  logic wrt,		// Enable writing to memory
	input  logic read,		// Enable reading from memory
	input  logic clk, rst
	);

	// Device Pins (all of them go to the SDRAM side on the control module
	output [12:0] DRAM_ADDR
	output [1:0] DRAM_BA
	output DRAM_CS_N
	output DRAM_CKE
	output DRAM_RAS_N
	output DRAM_CAS_N
	output DRAM_WE_N
	inout [15:0] DRAM_DQ
	output DRAM_UDQM
	output DRAM_LDQM
	output DRAM_CLK

	// HOST Side
	.REF_CLK(CLOCK_50),
	.RESET_N(test_software_reset_n),
	// FIFO Write Side 
	.WR_DATA(writedata),
	.WR(write),
	.WR_ADDR(0),
	.WR_MAX_ADDR(25'h1ffffff),
	.WR_LENGTH(9'h80),
	.WR_LOAD(!test_global_reset_n),
	.WR_CLK(clk_test),
	// FIFO Read Side 
	.RD_DATA(readdata),
	.RD(read),
	.RD_ADDR(0),								// Read odd field and bypess blanking
	.RD_MAX_ADDR(25'h1ffffff),
	.RD_LENGTH(9'h80),
	.RD_LOAD(!test_global_reset_n ),
	.RD_CLK(clk_test),
	// SDRAM Side
	.SA(DRAM_ADDR),							// SDRAM address output
	.BA(DRAM_BA),								// SDRAM bank address
	.CS_N(DRAM_CS_N),							// SDRAM chip selects
	.CKE(DRAM_CKE),							// SDRAM clock enable
	.RAS_N(DRAM_RAS_N),						// SDRAM row address strobe
	.CAS_N(DRAM_CAS_N),						// SDRAM column address strobe
	.WE_N(DRAM_WE_N),							// SDRAM write enable
	.DQ(DRAM_DQ),								// SDRAM data bus
	.DQM({DRAM_UDQM,DRAM_LDQM}),			// SDRAM data mask lines
	.SDR_CLK(DRAM_CLK)						// SDRAM clock



	
endmodule // Synchronous Dynamic Random Access Memory Controller
