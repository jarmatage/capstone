module id 
  #(ua=4)
	(
	 input  logic [6:0] IR,
	 output logic [ua-1:0] Uip
	);

always_comb begin
  unique casex (IR) 
    6'b0000000 :  Uip = 5'd9 ;   // HALT 
    6'b0000001 :  Uip = 5'd10 ;   // NOP 
    6'b0010011 :  Uip = 5'd11 ;   // RType 
    6'b0000011 :  Uip = 5'd12 ;   // Load 
    6'b1101111 :  Uip = 5'd13 ;   // JALR 
    6'b0100011 :  Uip = 5'd14 ;   // Store 
    6'b1100011 :  Uip = 5'd15 ;   // Branch 
    6'b0110111 :  Uip = 5'd16 ;   // LUI 
    6'b0010111 :  Uip = 5'd17 ;   // AUIPC 
    6'b1101111 :  Uip = 5'd18 ;   // JAL 
    6'b0001111 :  Uip = 5'd19 ;   // Fence 
    6'b1110011 :  Uip = 5'd20 ;   // ECALL 
    default:      Uip = 5'd8 ;   // #UD fault 
  endcase
end
endmodule 