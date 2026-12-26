# 8-bit ALU — VLSI Internship Project

A board-independent, combinational 8-bit arithmetic logic unit (ALU) written
in synthesizable Verilog. The project includes an explicit operation and flag
specification, a self-checking exhaustive testbench, waveform support, and a
GitHub Actions simulation check.

## Design overview

The ALU takes two 8-bit operands (`a`, `b`) and a 4-bit `opcode`. It returns an
8-bit `result` and five status flags. There is no clock or stored state: the
outputs are combinational functions of the current inputs.

```mermaid
flowchart LR
    A["Operand A (8 bits)"] --> ALU["8-bit combinational ALU"]
    B["Operand B (8 bits)"] --> ALU
    OP["Opcode (4 bits)"] --> ALU
    ALU --> R["Result (8 bits)"]
    ALU --> F["Zero, Negative, Carry, Borrow, Overflow"]
```

### Operations

| Opcode | Operation | Description |
|---|---|---|
| `0000` | ADD | `a + b`, keeping the low 8 result bits |
| `0001` | SUB | `a - b`, keeping the low 8 result bits |
| `0010` | AND | Bitwise `a & b` |
| `0011` | OR | Bitwise `a \| b` |
| `0100` | XOR | Bitwise `a ^ b` |
| `0101` | NOT A | Bitwise complement of `a` |
| `0110` | SHL | Logical left shift of `a` by `b[2:0]` |
| `0111` | SHR | Logical right shift of `a` by `b[2:0]` |
| `1000` | EQ | Result is `1` when `a == b`, otherwise `0` |
| `1001` | LTU | Result is `1` when unsigned `a < b`, otherwise `0` |
| `1010`–`1111` | Reserved | Result is `0` |

### Status flags

| Flag | Meaning |
|---|---|
| `zero` | `1` when the result is `0` |
| `negative` | Copy of `result[7]`, the result's most-significant bit |
| `carry_out` | Addition carry-out; for shifts, the last bit shifted out; otherwise `0` |
| `borrow_out` | `1` when unsigned subtraction needs a borrow (`a < b`); otherwise `0` |
| `overflow` | Signed two's-complement overflow for ADD or SUB; otherwise `0` |

For example, `8'hFF + 8'h01` produces result `8'h00`, `carry_out=1`, and
`zero=1`. For shifts, the low three bits of `b` are the shift amount; a shift
by zero sets `carry_out=0`. Comparison results are zero-extended 8-bit values
(`8'h00` or `8'h01`).

## Project files

- `alu.v` — synthesizable combinational ALU RTL with explicit opcode and flag
  behavior.
- `alu_tb.v` — directed edge cases plus exhaustive checks of all 16 opcodes
  and every pair of 8-bit operands. It reports failures and exits with an
  error if any expected value differs from the ALU output.
- `.github/workflows/alu-simulation.yml` — installs Icarus Verilog and runs
  the same compile and simulation commands on pushes to `main` and pull
  requests.

## Run the simulation

Install [Icarus Verilog](https://steveicarus.github.io/iverilog/) and open a
terminal in the project directory. On Windows, the installer is linked from
the [Icarus Windows downloads page](https://bleyer.org/icarus/). On Ubuntu or
Debian:

```sh
sudo apt update
sudo apt install iverilog gtkwave
```

Compile and run the testbench:

```sh
iverilog -g2012 -Wall -o alu_tb.vvp alu.v alu_tb.v
vvp alu_tb.vvp
```

The testbench checks 1,048,576 combinations (all 16 opcodes × 256 values of
`a` × 256 values of `b`) plus 19 named edge cases. A successful run ends with
`PASS: all 1048595 tests passed.`

To also create a GTKWave waveform of the 19 directed examples:

```sh
vvp alu_tb.vvp +wave
gtkwave alu_wave.vcd
```

Waveform capture stops before exhaustive testing so the VCD stays small. If
Windows does not recognize `iverilog` or `vvp` after installation, open a new
terminal or call them by their installation path, for example:

```powershell
& 'C:\iverilog\bin\iverilog.exe' -g2012 -Wall -o alu_tb.vvp alu.v alu_tb.v
& 'C:\iverilog\bin\vvp.exe' alu_tb.vvp
```

## VLSI learning goals and scope

- Read a combinational `case` statement and understand how each opcode selects
  a datapath operation.
- Distinguish unsigned carry/borrow from signed overflow.
- Use a self-checking testbench and exhaustive input testing.
- Inspect operand, opcode, result, and flag changes in a waveform.

This repository demonstrates RTL design and functional simulation. It does
not include an FPGA board wrapper, pin constraints, synthesis area/timing
reports, or physical layout. Those depend on the target board or technology
library and should be added only when your internship specifies a target.

## Possible next steps

1. Add a new operation and opcode, then extend the reference checks.
2. Synthesize the RTL with a tool such as Yosys or your lab's FPGA/ASIC flow and
   record the tool version, target, area, and timing assumptions.
3. If you have an FPGA board, add a separate top module and board-specific pin
   constraints.
