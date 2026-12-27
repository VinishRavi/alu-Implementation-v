# 8-bit ALU Technical Report

## 1. Design and architecture

This project implements a combinational 8-bit arithmetic logic unit in
synthesizable Verilog-2001 (`alu.v`). Its inputs are operands `a` and `b`
(8 bits each) and a 4-bit `opcode`. It produces an 8-bit `result` and the
`zero`, `negative`, `carry_out`, `borrow_out`, and `overflow` status flags.
There is no clock or stored state.

The opcode selects addition, subtraction, AND, OR, XOR, NOT A, logical left
shift, logical right shift, equality comparison, unsigned less-than, or a
reserved operation. Shift amounts use `b[2:0]`. Comparisons return `8'h01`
when true and `8'h00` otherwise; reserved opcodes return zero. The
[architecture diagram](architecture.png) groups these functions into
arithmetic, logic, shifter, and comparator blocks, followed by result
selection and flag generation. It is a conceptual RTL diagram, not a
gate-level netlist.

## 2. Status flag logic

Let `r` be the 8-bit result and let `a[7]` and `b[7]` be the operand sign bits.
The ALU distinguishes **unsigned carry/borrow** from **signed overflow**:

| Flag | Definition | Meaning |
|---|---|---|
| `zero` | `r == 8'h00` | The selected operation produced zero. |
| `negative` | `r[7]` | The most-significant result bit is set. |
| `carry_out` (ADD) | Bit 8 of `{1'b0, a} + {1'b0, b}` | Unsigned addition exceeded 255. |
| `borrow_out` (SUB) | `a < b` (unsigned) | Unsigned subtraction required a borrow. |
| `overflow` (ADD) | `~(a[7] ^ b[7]) & (a[7] ^ r[7])` | Same-sign operands produced a result with the opposite sign. |
| `overflow` (SUB) | `(a[7] ^ b[7]) & (a[7] ^ r[7])` | Different-sign operands produced a result with a sign different from `a`. |

Carry and borrow answer unsigned range questions; overflow answers whether a
signed two's-complement result is outside the representable range
(-128 through 127). They are not interchangeable. For example, `8'h7F +
8'h01` has signed overflow but no unsigned carry, while `8'hFF + 8'h01`
has unsigned carry but no signed overflow.

For shifts, `carry_out` is the last bit shifted out when the shift amount is
nonzero; shifting by zero sets it to zero. For all other non-arithmetic
operations, `carry_out`, `borrow_out`, and `overflow` are zero. `zero` and
`negative` are derived from `result` for every opcode.

## 3. Verification strategy and result

The self-checking testbench (`alu_tb.v`) first checks 19 named directed cases
covering arithmetic boundaries, signed overflow, unsigned borrow, logic,
shift carry and zero shifts, comparisons, and a reserved opcode. It then
exhaustively checks all 16 opcodes and all pairs of 8-bit operands:

`16 × 256 × 256 = 1,048,576` exhaustive input combinations.

Together, the directed and exhaustive phases check 1,048,595 cases. Each case
compares the result and all five flags against expected values from the
testbench reference model. The GitHub Actions run linked below passed the
simulation.

## 4. Generic synthesis result

The repository's Yosys script (`scripts/synth.ys`) reads `alu.v`, checks the
module hierarchy, runs generic synthesis, checks the synthesized design, and
prints cell statistics. The passing CI run used **Yosys 0.52** and reported:

| Reported statistic | Value |
|---|---:|
| Generic wires | 368 |
| Generic cells | 371 |

These are tool- and flow-specific generic netlist counts. They are **not**
physical area, gate count in a particular library, timing, or power results.
This project has no target FPGA part, ASIC standard-cell library, timing
constraints, or physical-design flow, so no such claims can be made from
these numbers.

**Reproduce the synthesis:** install Yosys, then run `make synth` from the
repository root (or `yosys -s scripts/synth.ys`). The results above are from
[GitHub Actions run 52048463267](https://github.com/VinishRavi/alu-Implementation-v/actions/runs/52048463267),
which also passed simulation and waveform generation.
