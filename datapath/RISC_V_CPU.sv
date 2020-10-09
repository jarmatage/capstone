module RISC_V_CPU(
	
	///////// CLOCKS /////////
	input logic CLOCK_50,
	input logic CLOCK2_50,
	input logic CLOCK3_50,
	input logic CLOCK4_50,
	
	///////// RESET /////////
	input logic RESET_N,

	///////// SWITCHES /////////
	input logic [9:0] SW,
	
	///////// KEY /////////
	input logic [3:0] KEY,
	
	///////// PS2 /////////
	input logic PS2_CLK,
	input logic PS2_CLK2,
	input logic PS2_DAT,
	input logic PS2_DAT2,
	
	///////// HEX /////////
	output logic [6:0] HEX0,
	output logic [6:0] HEX1,
	output logic [6:0] HEX2,
	output logic [6:0] HEX3,
	output logic [6:0] HEX4,
	output logic [6:0] HEX5,
	
	///////// LEDR /////////
	output logic [9:0] LEDR,
	
	///////// VGA /////////
	output logic [3:0] VGA_R,
	output logic [3:0] VGA_G,
	output logic [3:0] VGA_B,
	output logic VGA_HS,
	output logic VGA_VS,

	///////// SDRAM /////////
	inout  logic [15:0] DRAM_DQ,
	output logic [12:0] DRAM_ADDR,
	output logic [1:0] DRAM_BA,
	output logic DRAM_CAS_N, 
	output logic DRAM_CKE,
	output logic DRAM_CLK, 
	output logic DRAM_CS_N, 
	output logic DRAM_LDQM,
	output logic DRAM_RAS_N,
	output logic DRAM_UDQM,
	output logic DRAM_WE_N,

	///////// GPIO /////////
	inout logic [35:0] GPIO_0,
	inout logic [35:0] GPIO_1,

	///////// SD /////////
	inout  logic SD_CMD,
	inout  logic [3:0] SD_DATA,
	output logic SD_CLK
	
	);

	// Parameters
	parameter int bW=32;
	`include "sig_declare.h"
	
	// Internal Signals
	logic clk;						// cpu clock
	logic rst;						// cpu reset
	logic [bW-1:0] PC;			// Program counter
	logic [bW-1:0] nxtPC;		// Next program counter value
	logic [bW-1:0] incPC;		// Value to increment PC by
	logic [bW-1:0] IR;			// Instruction register
	logic [bW-1:0] RS1;			// Register file read value 1
	logic [bW-1:0] RS2;			// Register file read value 2
	logic [bW-1:0] RD;			// Register file write value
	logic [bW-1:0] ALU_in0;		// First ALU input
	logic [bW-1:0] ALU_in1;		// Second ALU input
	logic [bW-1:0] ALU_res;		// ALU result
	logic [bW-1:0] Mem_RD;		// SDRAM read signal
	logic [bW-1:0] WD;			// Write data sent to RF
	logic [bW-1:0] csr_read;	// CSR read value 
	logic [bW-1:0] csr_write;	// CSR write value 
	logic [bW-1:0] csr_load;	// value for determining csr_read 
	logic ALU_branch;				// Take branch when high

	// Clock and Reset Handling
	assign clk = CLOCK_50;
	assign rst = SW[0];
	
	// Instruction Register Components and Sign Extended Immediates
	logic [4:0] rs1;
	logic [4:0] rs2;
	logic [4:0] rd;
	logic [6:0] opcode;
	logic [6:0] func7;
	logic [2:0] func3;
	logic [11:0] csr_addr;
	logic [bW-1:0] imm_I;
	logic [bW-1:0] imm_S;
	logic [bW-1:0] imm_B;
	logic [bW-1:0] imm_U;
	logic [bW-1:0] imm_J;

	assign rs1      = IR[19:15];
	assign rs2      = IR[24:20];
	assign rd       = IR[11:7];
	assign opcode   = IR[6:0];
	assign func3    = IR[14:12];
	assign func7    = IR[31:25];
	assign csr_addr = IR[31:20];
	assign imm_I    = { {21{IR[31]}}, IR[30:20] };
	assign imm_S    = { {21{IR[31]}}, IR[30:25], IR[11:7] };
	assign imm_B    = { {20{IR[31]}}, IR[7], IR[30:25], IR[11:8], 1'b0 };
	assign imm_U    = { IR[31:12], 12'd0 };
	assign imm_J    = { {12{IR[31]}}, IR[19:12], IR[20], IR[30:21], 1'b0 };

	// Next Program Counter Select
	assign nxtPC = PC + incPC;
	assign incPC = Jtype ? imm_J : (JALR ? ALU_res : (ALU_branch ? imm_B : 32'd4));
	
	// Register File RD Select
	assign RD = JAL ? nxtPC : (LUI ? imm_U : WD);
	assign WD = MemtoReg ? Mem_RD : (CSRtoReg ? csr_read : ALU_res);

	// ALU input select
	assign ALU_in0 = AUIPC ? PC : RS1;
	assign ALU_in1 = Itype ? imm_I : (Stype ? imm_S : (Utype ? imm_U : RS2));
	
	// CSR write select
	assign csr_load = func3[2] ? {27'd0,rs1} : RS1;

	always_comb begin
		unique case (func3[1:0])	
			10	     : csr_read = csr_load | csr_read;
			11	     : csr_read = ~csr_load & csr_read;
			default : csr_read = csr_load;
		endcase
	end

	// Program Counter
	dffr #(bW) myPC( .d(nxtPC), .q(PC), .r(32'd0), .clk(clk), .en(PCen), .rst(rst) ); 

	// Instruction Register
	dffr #(bW) myPC( .d(nxtIR), .q(IR), .r(32'd0), .clk(clk), .en(IRen), .rst(rst) );
	
	// SD Card Reader (Instruction Memory)
	SD_top my_IM( .addr(PC), .IR(IR) );

	// Microcode (Controls Generation)
	microcode_top #(bW,uw,ua) my_ucode( .IR(IR), .sig(sig) );

	// Register File
	regfile #(bW) my_RF( 
		.rs1(rs1), 
		.rs2(rs2), 
		.rd(rd), 
		.RS1(RS1), 
		.RS2(RS2), 
		.RD(RD), 
		.clk(clk),
		.rst(rst),
		.wrt(regwrite) );

	// ALU
	ALU #(bW) my_ALU( 
		.in0(ALU_in0), 
		.in1(ALU_in1), 
		.res(ALU_res), 
		.branch(ALU_branch), 
		.func3(func3),
		.func7(func7),
		.op({Btype,Rtype});

	// CSR File
	csrfile #(bW,213) my_CSRs( 
		.addr(csr_addr),
		.RD(csr_write),
		.WD(csr_read),
		.clk(clk),
		.rst(rst),
		.wrt(csrwrite) );

	// SDRAM Controller
	SDRAM_top my_SDRAM(
		.addr(ALU_res),
		.RD(Mem_RD),
		.WD(RS2),
		.wrt(MemWrite),
		.read(MemRead),
		.clk(clk),
		.rst(rst) 
		.DQ(DRAM_DQ),
		.DRAM_ADDR(ADDR),
		.BA(DRAM_BA),
		.CAS(DRAM_CAS_N, 
		.CKE(DRAM_CKE,
		.DRAM_CLK(DRAM_CLK), 
		.CS(DRAM_CS_N), 
		.LDQM(DRAM_LDQM),
		.RAS(DRAM_RAS_N),
		.UDQM(DRAM_UDQM),
		.WE(DRAM_WE_N) );	
	
	// PS/2 mouse input reciever
	// mouse_top my_mouse( );

	// PS/2 keyboard input reciever
	// keyboard_top my_keys( );

	// Creates VGA raster scan
	// VGA_top my_VGA( );

endmodule // Top Module
