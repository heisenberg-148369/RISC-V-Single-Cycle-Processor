`include "instruction_fetch.sv"
`include "register_file.sv"
`include "ALU.sv"

module complete_datapath(
  input clk, reset, RegDst, RegWrite, ALUsrc, memRead, memWrite, MemToReg,branch, jump,
  input [2:0] ALUoperation,
  output [5:0] opcode,func  
);
  
   wire zero;
  wire [4:0] WA;
  wire [31:0] instruction, RD1, RD2,
  ALU_operand2, ALU_to_Mem, operand_32,
  Mem_or_ALU, AluData, MemData;
  
  
  instruction_fetch instruction_fetch(
            .reset(reset),
            .clk(clk),
            .zero(zero),
            .branch(branch),
            .jump(jump),
            .offset(operand_32),
            .instruction(instruction)
        );
  
  assign opcode = instruction[31:26];
  assign func = instruction[5:0];
  
  assign WA = (~RegDst)? instruction[20:16] : instruction[15:11];
  
  register_file reg_file(
    .RA1(instruction[25:21]), 
    .RA2(instruction[20:16]), 
    .WA(WA), 
    .WD(Mem_or_ALU), 
    .W(RegWrite),  
    .clk(clk), 
    .reset(reset),
    .RD1(RD1), 
    .RD2(RD2)
    );
  
  sign_extend sign_ext(
    .imm16(instruction[15:0]),
    .imm32(operand_32)
  );
  
  assign ALU_operand2 = (~ALUsrc)? RD2 : operand_32;
  
   ALU alu(
     .A(RD1),
     .B(ALU_operand2),
     .alu_op(ALUoperation), 
     .ZF(zero), 
     .result(AluData)
    );
  
    data_memory data_mem(
      .address(AluData),
      .write_data(RD2),
      .mem_read(memRead),
      .clk(clk),
      .mem_write(memWrite),
      .read_data(MemData)
     );
  
  assign Mem_or_ALU = (MemToReg) ?  (MemData): (AluData);
  
endmodule