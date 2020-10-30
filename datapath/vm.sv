module csrfile #(parameter int bW=32,csr_satp)
	(
	input  logic [11:0] VA,			// virtual address
	input  logic [bW-1:0] RD,		// read data
	output logic [bW-1:0] WD,		// write data
	output logic [bW-1:0] PA,		// physical Address
	input  logic clk, rst, wrt		// enable write at address "rd"
	);

	logic [21:0] ppn = csr_satp[21:0];
	logic [1:0] i = 2'b0; 			//i = level of the walk
//This part is the page table walker

	logic [bW-1:0] a = {ppn<<12};	
	logic [bW-1:0] pte = a + {VA[31:20]<<2};

// check for PMA and PMP exceptions
	unique casex (pte[3:0])

		4'b0001
		4'b0011
		4'b0111
		
// check for pte.v = 0, or if pte.r = 0 and pte.w = 1
// if any of the above are true then call page fault 

//i -1 

//if pte.x or pte.r = 1 go to step 5 
	
//successful addressing

	PA [11:0] = VA [11:0];
	PA [33:12] = pte[31:10];


		
		
			
	







endmodule // virtual memory file
