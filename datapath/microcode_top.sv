module microcode_top.sv #(parameter int bW,uw,ua)
  (
  input  logic [bW-1:0] IR,
  output logic [uw-1:0] sig
  )

  // Internal Signals
  logic [6:0] ID;
  logic [ua-1:0] UIP;
  logic [ua-1:0] nextUIP;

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
  
  endmodule // microcode generation
