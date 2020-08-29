// RISC_V.sv
// Reset is active low, keep SW0 at 1 to run the cpu, KEY0 is initially at 1 and goes to 0 when pressed 
module RISC_V_Machine
  #( bW = 32, aW = 13 )
	( 
	 output logic [aW-1:0] memAddr,
	 output logic [bW-1:0] readData,					// Fix BW parameters!!!
	 output logic [bW-1:0] writeData,
	 output logic writeEn, ohalt, oretire,
	 input  logic bclk, bclk2, KEY0, rst, SSM,      
	 output logic [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5,
	
	/*	
	///////// DRAM /////////
	input  logic [bW-1:0] DRAM_DQ_W,
	output logic [bW-1:0] DRAM_DQ_R,
	output logic [aW-1:0] DRAM_ADDR,
	output logic [1:0]    DRAM_BA,
	output logic DRAM_CAS_N, DRAM_CKE, DRAM_CLK, DRAM_CS_N, DRAM_LDQM, DRAM_RAS_N, DRAM_UDQM, DRAM_WE_N
	*/	
	);
	
	// clk becomes KEY0 when in single step mode (SW1) but otherwise equals slowclk.
	logic clk, slowclk; assign clk = SSM ? !KEY0 && rst : slowclk; 	
	
	// Creating a clock that is twice as slow as the board clock to counteract the ROM delay. 
	flipflop #(1) f0( .d(!slowclk), .q(slowclk), .clk(bclk), .rst(rst), .en(1'b1) );

/******************************************************** Declarations ********************************************************/
	
	// Including the signal declaration header file (sig_declare.h) here. Execute the cpu_perl_script to generate.
	`include "sig_declare.h"
	
	// Data path buses, each 32 bits wide
	logic [bW-1:0] MEM, MAR, PC, ALU, ALUSrc1, ALUSrc2, Zin, Z, DBus;	

	// Mircocode instruction pointer (UIP) and other sequencing engine buses
	logic [ua-1:0] UIP, ID, nextUIP;

	// Paging buses
	logic PG;
	logic [bW-1:0] BPR, PTE;
	
	// Instruction Register Components
	logic [bW-1:0] IR, nextIR;
	logic [4:0] rs1, rs2, rd;
	logic [6:0] opcode;
	logic [2:0] func3;
	logic [6:0] func7;
	logic [bW-1:0] imm_I, imm_U;
	assign rs1    = IR[19:15];
	assign rs2    = IR[24:20];
	assign rd     = IR[11:7];
	assign opcode = IR[6:0]; 
	assign func3  = IR[14:12];	
	assign func7  = IR[31:25];	
	assign imm_I  = IR[31] ?  {20'hFFFFF,IR[31:20]} : {20'd0,IR[31:20]};	// sign-extended I-type immediate
	assign imm_U  = {12'd0,IR[31:12]};					// shifted U-type immediate

	// Register File Outputs
	logic [bW-1:0] RS1, RS2, RD;	

	// The signals halt, retire and writeEn are outputs from this module but are specified from the microcode 
	assign ohalt   = halt;
	assign oretire = retire;
	assign writeEn = MEMen;

/************************************************* Sequencing Engine Hardware *************************************************/

	// Instantiation of the microstore (US) and instruction decoder (ID) modules
	id #(ua) my_id( .IR (IR) , .Uip(ID)  );
	ustore   my_us( .Uip(UIP), .sig(sig) );
	
	// micro instruction pointer register (UIP) 
	flipflop #(ua) myUIP( .d(nextUIP), .q(UIP), .clk(clk), .en(!halt), .rst(rst) );

	// A MUX stuck between the ID and UIP that determines the nextUIP
	always_comb begin
		unique case (1'b1)
			id2uip  : nextUIP = ID;
			gofetch : nextUIP = '0;
			halt    : nextUIP = UIP;
			default : nextUIP = UIP + 1'b1;
		endcase
	end

/***************************************************** Datapath Hardware *****************************************************/

	// Invoking the MAR, PC, IR and ALU output (Z) registers for the data path
	flipflop #(bW) myMAR( .d(DBus),   .q(MAR), .clk(clk), .en(MARen) , .rst(rst) );
	flipflop #(bW) myPC ( .d(DBus),   .q(PC) , .clk(clk), .en(PCen)  , .rst(rst) );
	flipflop #(bW) myZ  ( .d(ALU) ,   .q(Z)  , .clk(clk), .en(Zen), .rst(rst) );
	flipflop #(bW) myIR ( .d(nextIR), .q(IR) , .clk(clk), .en(IR1en || IR2en)  , .rst(rst) );
	
	// A MUX for writing the whole IR in a two step, 16-bit fetch cycle 
	nextIR = IR1en ? {16'd0,DBus[15:0]} : {DBus[15:0],IR[15:0]};
	
	// Instantiating the Instruction Memory (ROM) This is the read side!
	ROM myMEM( .address(memAddr), .clock(clk), .q(MEM) );
	
	// Instantiating the Register File or Accumulator. Addresses are lowercase while outputs are uppercase
	RegFile myRF( .rs1(rs1), .rs2(rs2), .rd(rd), .d(DBus), .RS1(RS1), .RS2(RS2), .RD(RD), .wrt(ACCen), .clk(clk), .rst(rst) );

	//A MUX that drives the data bus based upon the out values from "sig"  
	always_comb begin
		unique case (1'b1)
			MEMout : DBus = MEM;
			PCout  : DBus = PC;
			Zout   : DBus = Z;
			default: DBus = 32'b0;
		endcase
	end
	
/****************************************************** Paging Hardware ******************************************************/

	// Page table entry register, base paging address register and page enable register 
	flipflop #(bW) myPTE( .d(DBus),  .q(PTE), .clk(clk), .en(PTEen), .rst(rst) );
	flipflop #(bW) myBPR( .d(DBus),  .q(BPR), .clk(clk), .en(BPRen), .rst(rst) );
	flipflop #(1)  myPG ( .d(IR[0]), .q(PG) , .clk(clk), .en(PGen) , .rst(rst) );	

	// A MUX that determines the memory address depending on the current paging signals
	always_comb begin 
		priority case (1'b1)
			!PG    : memAddr = { 2'd0, MAR }; 
			PTEen  : memAddr = { BPR, MAR[5:4] };
			PTEout : memAddr = { PTE[5:2], MAR[3:0] };
			default: memAddr = { 2'd0, MAR };
		endcase
	end

/************************************************************ ALU ************************************************************/
	
	// func7 decoder for certain instructions, outputs an ALU opcode that controls the case statement
	logic ALUOp, Rtype, Itype;
	assign Rtype = (opcode == 7'b0110011); 
	assign Itype = (opcode == 7'b0010011); 
	assign ALUOp = func7[5] && (Rtype || Itype); 

	// The second input to the ALU is determined based upon the instruction type. 	
	assign ALUSrc1 = RS1;
	assign ALUSrc2 = Rtype ? RS2 : imm_I;
	
	// R-type (OPCODE 0110011) and I-type (OPCODE 0010011) ALU operations 
	always_comb begin  					
		unique case ({ALUOp,func3})		
			0000: ALU = ALUSrc1 + ALUSrc2;   		// ADD	// ADDI
			1000: ALU = ALUSrc1 - ALUSrc2;   		// SUB
			0001: ALU = ALUSrc1 << ALUSrc2;  		// SLL	// SLLI
			0010: ALU = ALUSrc1 < ALUSrc2;   		// SLT	// SLTI  
			0011: ALU= {1'b0,ALUSrc1} < {1'b0,ALUSrc2};   	// SLTU // SLTIU
			0100: ALU = ALUSrc1^ALUSrc2;     		// XOR  // XORI
			0101: ALU = ALUSrc1 >> ALUSrc2;  		// SRL	// SRLI
			1101: ALU = ALUSrc1 >>> ALUSrc2; 		// SRA	// SRAI
			0110: ALU = ALUSrc1 | ALUSrc2;   		// OR	// ORI
			0111: ALU = ALUSrc1 & ALUSrc2;  		// AND	// ANDI
			default: ALU = 32'b0;
		endcase
	end

	always_comb begin
		unique case (func3)							// I-Types OPCODE 0010011
			000: ALU_I = S1 + imm_I; 					// ADDI	
			010: ALU_I = S1 < imm_I;					// SLTI
			011: ALU_I = {1'b0,S1} < {1'b0,imm_I};				// SLTIU
			100: ALU_I = S1^imm_I;						// XORI
			110: ALU_I = S1 | imm_I;					// ORI
			111: ALU_I = S1 & imm_I;					// ANDI
			001: ALU_I = S1 << imm_I[4:0];					// SLLI
			101: ALU_I = func7[5] ? S1 >> imm_I[4:0] : S1 >>> imm_I[4:0];	// SRLI and SRAI (uses func7)
			default: ALU_I = 32'b0;
		endcase
	end
			
	always_comb begin
		priority case (1'b1)
			pass:	 Zin = DBus;
			aluinc:  Zin = DBus + 1'b1;
			default: Zin = ALU;
		endcase
	end

	logic Branch;
	
	always_comb begin
		unique case (func3)				// B-Types OPCODE 1100011
			000: Branch = rs1 == rs2;		// BEQ	B-Types OPCODE 1100011	op_id 11
			001: Branch = rs1 !== rs2; 		// BNE
			100: Branch = rs1 < rs2;		// BLT
			101: Branch = rs1 >= rs2;		// BGE
			110: Branch = {1'b0,rs1} < {1'b0,rs2};	// BLTU
			111: Branch = {1'b0,rs1} >= {1'b0,rs2};	// BGEU
		 	default : Branch = 1'b0;					
		endcase
	end
	
/******************************************************** Hex Display *****************************************************/
	
	// Modules that convert a 4'bit binary input into a hex display
	hexdisplay h0( .hdigit(4'd0), .en(1'b0), .HEX( HEX0 ) );
	hexdisplay h1( .hdigit(4'd0), .en(1'b0), .HEX( HEX1 ) );
	hexdisplay h2( .hdigit(4'd0), .en(1'b0), .HEX( HEX2 ) );
	hexdisplay h3( .hdigit(4'd0), .en(1'b0), .HEX( HEX3 ) );
	hexdisplay h4( .hdigit(4'd0), .en(1'b0), .HEX( HEX4 ) );
	hexdisplay h5( .hdigit(4'd0), .en(1'b0), .HEX( HEX5 ) );
		
/**************************************************** SDRAM Controller ****************************************************/

/*	
	logic          read;
	logic          clk_test;
	assign Sdram_Control.DQ = read ? DRAM_DQ_R : DRAM_DQ_W;

//	SDRAM frame buffer
	Sdram_Control	u1(	
		//	HOST Side
		.REF_CLK(bclk),
		.RESET_N(test_software_reset_n),
		//	FIFO Write Side 
		.WR_DATA(writeData),
		.WR(write),
		.WR_ADDR(0),
		.WR_MAX_ADDR(25'h1ffffff),		//	
		.WR_LENGTH(9'h80),
		.WR_LOAD(!test_global_reset_n ),
		.WR_CLK(clk_test),
		//	FIFO Read Side 
		.RD_DATA(readData),
		.RD(read),
		.RD_ADDR(0),			//	Read odd field and bypess blanking
		.RD_MAX_ADDR(25'h1ffffff),
		.RD_LENGTH(9'h80),
		.RD_LOAD(!test_global_reset_n ),
		.RD_CLK(clk_test),
		//	SDRAM Side
		.SA(DRAM_ADDR),
		.BA(DRAM_BA),
		.CS_N(DRAM_CS_N),
		.CKE(DRAM_CKE),
		.RAS_N(DRAM_RAS_N),
		.CAS_N(DRAM_CAS_N),
		.WE_N(DRAM_WE_N),
				//.DQ(),
		.DQM({DRAM_UDQM,DRAM_LDQM}),
		.SDR_CLK(DRAM_CLK)	
		);
							
	logic  test_software_reset_n;
	logic  test_global_reset_n;
	logic  test_start_n;

	logic  sdram_test_pass;
	logic  sdram_test_fail;
	logic  sdram_test_complete;
	
	pll_test u0(
		.refclk(bclk2),   //  refclk.clk
		.rst(1'b0),      //   reset.reset
		.outclk_0(clk_test), // outclk0.clk
		.outclk_1()  // outclk1.clk
		);	
	
	RW_Test u2(
		.iCLK(clk_test),
		.iRST_n(test_software_reset_n),
		.iBUTTON(test_start_n),
		.write(write),
		.writedata(writeData),
		.read(read),
		.readdata(readData),
		.drv_status_pass(sdram_test_pass),
		.drv_status_fail(sdram_test_fail),
		.drv_status_test_complete(sdram_test_complete)
		);
	
*/	
	
endmodule
