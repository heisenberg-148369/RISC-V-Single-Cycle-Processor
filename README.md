# 32-bit Single-Cycle Processor (System Verilog)

A 32-bit single-cycle processor with a MIPS-style instruction set. Every instruction finishes in one clock cycle.
The RTL is written in Verilog and saved as SystemVerilog (`.sv`). It was simulated with **Icarus Verilog**, and the waveforms were viewed in **GTKWave**.

## Architecture

![Processor architecture]
<img width="2560" height="1640" alt="image" src="https://github.com/user-attachments/assets/e871cd6e-1d08-4534-9232-04d112706eb0" />


**Instruction flow:** PC → Instruction Memory → Control Unit + Register File → ALU → Data Memory → write back.
**Next PC:** PC + 4, the branch target (`beq`), or the jump target (`j`).

## Instruction set

| Type | Format (bits) | Instructions |
|---|---|---|
| **R** (register) | `opcode[31:26] rs rt rd shamt funct[5:0]` | `add`, `sub`, `and`, `or`, `slt` |
| **I** (immediate) | `opcode[31:26] rs rt imm[15:0]` | `addi`, `lw`, `sw`, `beq` |
| **J** (jump) | `opcode[31:26] target[25:0]` | `j` |

| Instruction | Opcode / funct | Operation |
|---|---|---|
| `add rd, rs, rt` | 000000 / 100000 | rd = rs + rt |
| `sub rd, rs, rt` | 000000 / 100010 | rd = rs − rt |
| `and rd, rs, rt` | 000000 / 100100 | rd = rs & rt |
| `or rd, rs, rt` | 000000 / 100101 | rd = rs \| rt |
| `slt rd, rs, rt` | 000000 / 101010 | rd = (rs < rt) ? 1 : 0 |
| `addi rt, rs, imm` | 001000 | rt = rs + imm |
| `lw rt, imm(rs)` | 100011 | rt = Mem[rs + imm] |
| `sw rt, imm(rs)` | 101011 | Mem[rs + imm] = rt |
| `beq rs, rt, off` | 000100 | if rs == rt: PC = PC + 4 + off×4 |
| `j target` | 000010 | PC = {PC+4[31:28], target, 00} |

## Files

| Folder / file | Contents |
|---|---|
| `rtl/design.sv` | Top module, Control Unit, ALU Control |
| `rtl/complete_datapath.sv` | Datapath: connects all blocks and muxes |
| `rtl/instruction_fetch.sv` | PC, PC+4 adder, instruction memory, branch/jump logic |
| `rtl/register_file.sv` | Register file (32 × 32-bit) and data memory |
| `rtl/ALU.sv` | ALU and sign extend |
| `tb/` | Testbenches: ALU, register file, Fibonacci |
| `results/` | Text output, `.vcd` waveforms, waveform pictures |

## Run

```bash
bash scripts/run_all.sh              # runs all testbenches, saves output in results/
gtkwave results/fibonacci_tb.vcd     # view a waveform
```

## Test results

| Testbench | What it tests | Result |
|---|---|---|
| ALU | all operations, zero flag, overflow, signed compare | ✅ 14/14 |
| Register file | read/write on both ports, write-enable, reset | ✅ 9/9 |
| Fibonacci | whole processor: computes Fib(0..32) into memory | ✅ 33/33 |

The **Fibonacci test** checks that all blocks work together. It uses `addi`, `add`, `sw`, `beq` and `j` in a loop, and a single wrong value would spoil every value after it.

<details>
<summary>Waveforms (click to open)</summary>

**ALU**
![ALU waveform](results/alu_tb_waveform.png)

**Register file**
![Register file waveform](results/register_file_tb_waveform.png)

**Fibonacci: start**
![Fibonacci start](results/fibonacci_tb_waveform_start.png)

**Fibonacci: end** (last value 2,178,309 stored, loop exits, PC stays at 0x44)
![Fibonacci end](results/fibonacci_tb_waveform_end.png)

</details>

Known limitations
Register $0 can be written (in standard MIPS it is always 0).
R-type instructions with an unsupported funct code are executed as add.
The register file is not cleared by reset (only the PC is).
No overflow exception for add / addi; results wrap around.

