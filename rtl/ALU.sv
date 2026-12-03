module ALU(
  input [31:0] A, B,
  input [2:0] alu_op,
  output reg [31:0] result,
  output reg ZF
);
  always @(*) begin
    case (alu_op)
      3'b000:  result = A & B;
      3'b001:  result = A | B;
      3'b010:  result = A + B;
      3'b110:  result = A - B;
      3'b111:  result = ($signed(A) < $signed(B)) ? 32'd1 : 32'd0;
      default: result = 32'd0;
    endcase
    ZF = (result == 32'd0);
  end
endmodule


module sign_extend(input [15:0] imm16, output [31:0] imm32);
  
  assign imm32 = (imm16[15] == 1'b1)? {{16{1'b1}},imm16} :{{16{1'b0}},imm16};

endmodule