// ============================================================
// Fibonacci testbench (full processor)
// Loads a program that computes the Fibonacci sequence and
// stores it in data memory: Mem[0]=0, Mem[1]=1, Mem[2]=1 ...
// At the end the memory is compared with the correct values.
// ============================================================
`timescale 1ns/1ps

module fibonacci_tb;

  reg clk, reset;
  integer i, pass = 0, fail = 0;
  reg [31:0] expected [0:32];

  // Device under test: the whole processor
  RISC_v_datapath uut(.clk(clk), .reset(reset));

  // 10 ns clock
  initial clk = 0;
  always #5 clk = ~clk;

  initial begin
    $dumpfile("fibonacci_tb.vcd");
    $dumpvars(0, fibonacci_tb);

    reset = 0;                          // reset is active LOW: hold in reset

    // clear registers, instruction memory and data memory
    for (i = 0; i < 32;   i = i + 1) uut.datapath.reg_file.registers[i] = 0;
    for (i = 0; i < 1024; i = i + 1) begin
      uut.datapath.instruction_fetch.instruction_memory.memory[i] = 0;
      uut.datapath.data_mem.Memory[i] = 0;
    end

    // ---------------- program ----------------
    //  1: addi r0, r0, 0       a = 0
    //  2: addi r1, r1, 1       b = 1
    //  3: addi r31, r31, 0     address = 0
    //  4: sw   r0, 0(r31)      Mem[0] = 0
    //  5: addi r31, r31, 4     address += 4
    //  6: sw   r1, 0(r31)      Mem[1] = 1
    //  7: addi r3, r3, 0       i = 0
    //  8: addi r4, r4, 31      limit = 31
    //  9: beq  r3, r4, +7      loop: if i == 31 goto end
    // 10: add  r5, r0, r1      c = a + b
    // 11: addi r31, r31, 4     address += 4
    // 12: sw   r5, 0(r31)      Mem[i+2] = c
    // 13: addi r0, r1, 0       a = b
    // 14: addi r1, r5, 0       b = c
    // 15: addi r3, r3, 1       i++
    // 16: j    9               goto loop
    // 17: j    17              end: stay here
    uut.datapath.instruction_fetch.instruction_memory.memory[1]  = 32'b001000_00000_00000_0000000000000000;
    uut.datapath.instruction_fetch.instruction_memory.memory[2]  = 32'b001000_00001_00001_0000000000000001;
    uut.datapath.instruction_fetch.instruction_memory.memory[3]  = 32'b001000_11111_11111_0000000000000000;
    uut.datapath.instruction_fetch.instruction_memory.memory[4]  = 32'b101011_11111_00000_0000000000000000;
    uut.datapath.instruction_fetch.instruction_memory.memory[5]  = 32'b001000_11111_11111_0000000000000100;
    uut.datapath.instruction_fetch.instruction_memory.memory[6]  = 32'b101011_11111_00001_0000000000000000;
    uut.datapath.instruction_fetch.instruction_memory.memory[7]  = 32'b001000_00011_00011_0000000000000000;
    uut.datapath.instruction_fetch.instruction_memory.memory[8]  = 32'b001000_00100_00100_0000000000011111;
    uut.datapath.instruction_fetch.instruction_memory.memory[9]  = 32'b000100_00011_00100_0000000000000111;
    uut.datapath.instruction_fetch.instruction_memory.memory[10] = 32'b000000_00000_00001_00101_00000_100000;
    uut.datapath.instruction_fetch.instruction_memory.memory[11] = 32'b001000_11111_11111_0000000000000100;
    uut.datapath.instruction_fetch.instruction_memory.memory[12] = 32'b101011_11111_00101_0000000000000000;
    uut.datapath.instruction_fetch.instruction_memory.memory[13] = 32'b001000_00001_00000_0000000000000000;
    uut.datapath.instruction_fetch.instruction_memory.memory[14] = 32'b001000_00101_00001_0000000000000000;
    uut.datapath.instruction_fetch.instruction_memory.memory[15] = 32'b001000_00011_00011_0000000000000001;
    uut.datapath.instruction_fetch.instruction_memory.memory[16] = 32'b000010_00000000000000000000001001;
    uut.datapath.instruction_fetch.instruction_memory.memory[17] = 32'b000010_00000000000000000000010001;

    // release reset after 2 clock cycles
    #20 reset = 1;

    // let the program run (it needs about 260 cycles)
    #3000;

    // ---------------- check results ----------------
    expected[0] = 0; expected[1] = 1;
    for (i = 2; i <= 32; i = i + 1) expected[i] = expected[i-1] + expected[i-2];

    $display("");
    $display("========== FIBONACCI RESULTS ==========");
    $display(" index | memory value | expected | status");
    for (i = 0; i <= 32; i = i + 1) begin
      if (uut.datapath.data_mem.Memory[i] === expected[i]) begin
        $display("  %3d  | %12d | %8d | PASS", i, uut.datapath.data_mem.Memory[i], expected[i]);
        pass = pass + 1;
      end else begin
        $display("  %3d  | %12d | %8d | FAIL", i, uut.datapath.data_mem.Memory[i], expected[i]);
        fail = fail + 1;
      end
    end
    $display("=======================================");
    $display("FIBONACCI: %0d passed, %0d failed", pass, fail);
    if (fail == 0) $display("ALL FIBONACCI TESTS PASSED");
    $finish;
  end

  // print every memory write while the program runs
  always @(posedge clk)
    if (reset && uut.datapath.memWrite)
      $display("%0d ns: Mem[%0d] <= %0d", $time, uut.datapath.AluData >> 2, uut.datapath.RD2);

endmodule
