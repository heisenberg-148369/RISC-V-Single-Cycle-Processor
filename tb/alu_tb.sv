// ============================================================
// ALU testbench
// Tests every ALU operation: AND, OR, ADD, SUB, SLT
// and checks the Zero Flag (ZF).
// ============================================================
`timescale 1ns/1ps

module alu_tb;

  reg  [31:0] A, B;
  reg  [2:0]  alu_op;
  wire [31:0] result;
  wire        ZF;

  integer pass = 0, fail = 0;

  // Device under test
  ALU dut(.A(A), .B(B), .alu_op(alu_op), .result(result), .ZF(ZF));

  // Apply one test and compare with the expected value
  task check(input [2:0] op, input [31:0] a, input [31:0] b,
             input [31:0] expected, input [8*5:1] name);
    begin
      alu_op = op; A = a; B = b;
      #10;
      if (result === expected && ZF === (expected == 0)) begin
        $display("PASS  %s  A=%h  B=%h  result=%h  ZF=%b", name, A, B, result, ZF);
        pass = pass + 1;
      end else begin
        $display("FAIL  %s  A=%h  B=%h  result=%h  expected=%h  ZF=%b", name, A, B, result, expected, ZF);
        fail = fail + 1;
      end
    end
  endtask

  initial begin
    $dumpfile("alu_tb.vcd");
    $dumpvars(0, alu_tb);

    $display("========== ALU TEST ==========");
    //     op      A             B             expected      name
    check(3'b000, 32'hF0F0F0F0, 32'hFF00FF00, 32'hF000F000, "AND  ");
    check(3'b000, 32'h12345678, 32'h00000000, 32'h00000000, "AND  ");
    check(3'b001, 32'hF0F0F0F0, 32'h0F000F00, 32'hFFF0FFF0, "OR   ");
    check(3'b001, 32'h00000000, 32'h00000000, 32'h00000000, "OR   ");
    check(3'b010, 32'd5,        32'd7,        32'd12,       "ADD  ");
    check(3'b010, 32'hFFFFFFFD, 32'd5,        32'd2,        "ADD  ");  // -3 + 5
    check(3'b010, 32'h7FFFFFFF, 32'd1,        32'h80000000, "ADD  ");  // overflow wraps
    check(3'b110, 32'd20,       32'd8,        32'd12,       "SUB  ");
    check(3'b110, 32'd8,        32'd20,       32'hFFFFFFF4, "SUB  ");  // = -12
    check(3'b110, 32'd9,        32'd9,        32'd0,        "SUB  ");  // equal -> ZF=1
    check(3'b111, 32'd3,        32'd9,        32'd1,        "SLT  ");  // 3 < 9
    check(3'b111, 32'd9,        32'd3,        32'd0,        "SLT  ");  // 9 < 3 ? no
    check(3'b111, 32'hFFFFFFFF, 32'd3,        32'd1,        "SLT  ");  // -1 < 3 (signed)
    check(3'b011, 32'd5,        32'd5,        32'd0,        "UNDEF");  // unused op -> 0

    $display("==============================");
    $display("ALU: %0d passed, %0d failed", pass, fail);
    if (fail == 0) $display("ALL ALU TESTS PASSED");
    $finish;
  end

endmodule
