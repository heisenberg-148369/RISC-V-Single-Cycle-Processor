`include"complete_datapath.sv"

module control_unit_datapath(
  input [5:0] opcode,    
  output reg RegWrite,  
  output reg MemToReg, 
  output reg RegDst,
  output reg ALUsrc,  
  output reg branch,   
  output reg jump, 
  output reg memWrite,  
  output reg memRead,
  output reg [1:0] ALUop
);
  
    always @(*) begin   
      case (opcode)  
        6'b000000 : begin // R_Type instruction
          RegWrite = 1;  
          MemToReg = 0; 
          RegDst = 1; 
          ALUsrc = 0;  
          branch = 0;    
          memWrite = 0;  
          ALUop = 2'b10;  
          memRead = 0;  
          jump = 0;
        end 
              
        6'b100011 : begin  // load (lw) instruction
          RegWrite = 1;  
          MemToReg = 1; 
          RegDst = 0; 
          ALUsrc = 1;  
          branch = 0;    
          memWrite = 0;  
          ALUop = 2'b00;  
          memRead = 1;  
          jump = 0;
        end 
        
        6'b101011 : begin  // store (sw) instruction
          RegWrite = 0;  
          MemToReg = 1'bx; 
          RegDst = 1'bx; 
          ALUsrc = 1;  
          branch = 0;    
          memWrite = 1;  
          ALUop = 2'b00;  
          memRead = 0;  
          jump = 0;  
        end 
              
        6'b000100 : begin  // beq instruction
          RegWrite = 0;  
          MemToReg = 1'b0; 
          RegDst = 1'b0; 
          ALUsrc = 0;  
          branch = 1;    
          memWrite = 0;  
          ALUop = 2'b01;  
          memRead = 0;  
          jump = 0;
        end 
              
        6'b001000 : begin  // addi instruction
          RegWrite = 1;  
          MemToReg = 0; 
          RegDst = 0; 
          ALUsrc = 1;  
          branch = 0;    
          memWrite = 0;  
          ALUop = 2'b00;  
          memRead = 0;  
          jump = 0;
        end 
            
        6'b000010 : begin  // jump instruction
          RegWrite = 0;  
          MemToReg = 1'b0; 
          RegDst = 1'b0; 
          ALUsrc = 1'b0;  
          branch = 0;    
          memWrite = 0;  
          ALUop = 2'b0;  
          memRead = 0;  
          jump = 1;
        end 
        
        default : begin
          RegWrite = 0;  
          MemToReg = 1'b0; 
          RegDst = 1'b0; 
          ALUsrc = 1'b0;  
          branch = 0;    
          memWrite = 0;  
          ALUop = 2'b0;  
          memRead = 0;  
          jump = 0;
        end
        
      endcase
      
    end
  
endmodule


module alu_control_datapath(
 
     input   [1:0] ALUop,
     input   [5:0] func,
     output  reg [2:0] ALUoperation
);
      
     always @(*) begin 
       case (ALUop)
         2'b00 : 
           ALUoperation = 3'b010; // add
          
         2'b01 : 
           ALUoperation = 3'b110; // subtract
          
         2'b10 : begin
           case (func)
             6'b100000 :
               ALUoperation = 3'b010;
             
             6'b100010 :
               ALUoperation = 3'b110; // subtract
                  
             6'b100100 :
               ALUoperation = 3'b000; // and
                  
             6'b100101 : 
               ALUoperation = 3'b001; // or 
                  
             6'b101010 : 
               ALUoperation = 3'b111; // set less than (SLT)
                
             default: ALUoperation = 3'b010;
           endcase
         end
         
         default: ALUoperation = 3'b010;
         
       endcase
    end
  
endmodule


module RISC_v_datapath(
      input clk,
      input reset
    );
    
    wire RegDst, RegWrite, ALUsrc, memRead, memWrite, MemToReg, branch, jump;
    wire [5:0] opcode, func;
    wire [2:0] ALUoperation;
    wire [1:0] ALUop;
    
    control_unit_datapath control_unit(
         .opcode(opcode),
         .RegWrite(RegWrite),  
         .MemToReg(MemToReg), 
         .RegDst(RegDst),
         .ALUsrc(ALUsrc),  
         .branch(branch),   
         .jump(jump), 
         .memWrite(memWrite),  
         .memRead(memRead),
         .ALUop(ALUop)
    );
    
    
    alu_control_datapath alu_control(
         .ALUop(ALUop),
         .func(func), 
         .ALUoperation(ALUoperation)
    );
    
    
    complete_datapath datapath(
        .clk(clk), 
        .reset(reset), 
        .RegDst(RegDst), 
        .RegWrite(RegWrite), 
        .ALUsrc(ALUsrc), 
        .memRead(memRead), 
        .memWrite(memWrite), 
        .MemToReg(MemToReg),
        .branch(branch), 
        .jump(jump),
        .ALUoperation(ALUoperation),
        .opcode(opcode),
        .func(func)
    );
    
endmodule