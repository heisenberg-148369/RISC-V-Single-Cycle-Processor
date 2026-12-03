// Code your design here

/////////////////////////////////////

module instruction_memory(
  input [31:0]address, input reset,
  output [31:0] instruction
);
  
  reg [31:0] memory [1023:0];
  assign instruction = (reset==1'b0) ? (32'b0) : (memory[address[31:2]]);
  
endmodule

/////////////////////////////////////

module program_counter(
  input [31:0] next_pc,
  input clk, reset,
  output reg [31:0] pc
);
  
  // the pc has synchronous rest
  always @(posedge clk) begin
    
    pc <= (reset ==1'b0) ? (32'b0) : (next_pc);
  
  end
endmodule

/////////////////////////////////////

module pc_adder(
  input [31:0] current_address,
  output [31:0] current_address_p4
);
  
  assign current_address_p4 = current_address + 4;
  
endmodule

/////////////////////////////////////

module instruction_fetch(
  input reset, clk, zero, branch, jump,
  input [31:0] offset,
  output [31:0] instruction
);
  
  wire [31:0] JTA, BTA, Branch_address;
  wire [31:0] pc_address, new_pc_address,pc_address_p4;
  
  program_counter program_counter(
    .next_pc(new_pc_address),
    .clk(clk), .reset(reset),
    .pc(pc_address)
  );
  
  pc_adder pc_add(
    .current_address(pc_address),
    .current_address_p4(pc_address_p4)
  );
  
  instruction_memory instruction_memory(
    .address(pc_address), .reset(reset),
    .instruction(instruction)
  );
  
  assign BTA = pc_address_p4 + (offset << 2);
  
  assign JTA = {pc_address_p4[31:28], {instruction[25:0], 2'b00}};
  
  assign Branch_address = (zero & branch) ? (BTA) : (pc_address_p4);
  
  assign new_pc_address = (jump) ? (JTA) : (Branch_address);
  
endmodule

/////////////////////////////////////