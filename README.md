# 8-bit ALU — VLSI Internship Project

[![ALU verification](https://github.com/VinishRavi/alu-Implementation-v/actions/workflows/alu-simulation.yml/badge.svg?branch=main)](https://github.com/VinishRavi/alu-Implementation-v/actions/workflows/alu-simulation.yml)

A board-independent, combinational 8-bit arithmetic logic unit (ALU) written
in synthesizable Verilog. The project includes an explicit operation and flag
specification, a self-checking exhaustive testbench, waveform support, a
reproducible Yosys synthesis script, an architecture diagram, and GitHub Actions
checks.

## Design overview

The ALU takes two 8-bit operands (`a`, `b`) and a 4-bit `opcode`. It returns an
8-bit `result` and five status flags. There is no clock or stored state: the
outputs are combinational functions of the current inputs.

![Conceptual RTL architecture showing operand buses, arithmetic, logic,
shifter, comparator, result selection, and status flags](docs/architecture.png)

This is a conceptual RTL block diagram, not a gate-level schematic or a
technology-specific synthesis result. The operation blocks and result mux
illustrate the functions described by the `case` statement in `alu.v`.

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
- `alu_interactive_tb.v` — optional Icarus Verilog console interface for typing
  an operation and two decimal operands; the synthesizable ALU RTL is
  unchanged.
- `ui/index.html` — responsive browser UI for entering operands, choosing an
  operation, and viewing the result and status flags.
- `data/alu_test_vectors.csv` — 19 directed input/output examples with expected
  status flags; this is a verification dataset, not training data.
- `docs/architecture.png` — conceptual RTL datapath diagram showing the
  operation units, opcode control, result mux, and status flags.
- `docs/synthesis_report.md` — offline summary of the architecture, flag
  equations, verification strategy, and qualified Yosys synthesis statistics.
- `docs/sim_log.txt` — captured Icarus Verilog output showing directed-case
  passes and the exhaustive-test summary.
- `scripts/synth.ys` — checks the module hierarchy, synthesizes the ALU with
  Yosys, checks the synthesized design, and prints generic cell statistics.
- `Makefile` — shortcuts for simulation, waveform generation, synthesis, and
  cleanup.
- `.github/workflows/alu-simulation.yml` — runs the simulation, waveform,
  synthesis, and cleanup Makefile targets on pushes to `main` and pull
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

Captured Icarus Verilog output:

```text
PASS: add without carry
PASS: add with carry
PASS: signed add overflow
...
PASS: reserved opcode
PASS: all 1048595 tests passed.
```

See the [complete simulation log](docs/sim_log.txt) for all 19 directed-case
results and the exhaustive-test summary.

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

## Try operations interactively

Run the separate console testbench with Icarus Verilog:

```sh
make interactive
```

Type an operation and two decimal byte operands (0–255), separated by spaces.
For example, `ADD 255 1` returns `R=0 (0x00)` with carry and zero set. Supported
operation names are `ADD`, `SUB`, `AND`, `OR`, `XOR`, `NOT`, `SHL`, `SHR`,
`EQ`, and `LTU`. Use `HELP` for a reminder or `QUIT` to exit. The existing
`alu.v` design and exhaustive testbench are unchanged; this is a simulation
interface, not a physical keyboard or FPGA input feature.

For a visual browser interface, open [`ui/index.html`](ui/index.html) directly
in a browser. It provides decimal operand fields, an operation selector, the
result in decimal/hex/binary, and live status flags. This standalone learning
UI mirrors the RTL behavior in JavaScript; it does not connect to Icarus
Verilog or alter the synthesizable design. Download the
[19 directed ALU test vectors](data/alu_test_vectors.csv) to inspect sample
inputs, expected results, and flags. Use the UI's **Load test-vector dataset**
field to open the CSV and run a selected case against its expected result and
flags. This is verification data, not training data; no external dataset is
required for this deterministic digital circuit.

The checked-in image below is a static rendering of the 19 directed cases from
the actual VCD data. Run `make wave` to create the ignored raw `.vcd` and open
it in GTKWave for interactive inspection.

![Waveform preview of the 19 directed ALU test cases](docs/waveform.png)

## Make shortcuts

With GNU Make installed and the tools on `PATH`, use:

```sh
make sim
make interactive
make wave
make synth
make clean
```

`make clean` removes generated simulation outputs and logs.

## Synthesize and inspect generic logic

Install [Yosys](https://yosyshq.net/yosys/) and run this from the project
directory:

```sh
yosys -s scripts/synth.ys
```

The script checks the hierarchy, synthesizes the `alu` module, checks the
result, and prints generic logic-cell counts. GitHub Actions runs this script
alongside the testbench; its log is the reproducible synthesis report. A
reference run with Yosys 0.52-2 reported 371 generic logic cells and 368
wires; see the [latest verified CI run](https://github.com/VinishRavi/alu-Implementation-v/actions/runs/52048463267).

These generic counts are **not** ASIC area or timing estimates. Meaningful
area and delay numbers require a selected FPGA part or ASIC standard-cell
library plus target constraints. This flow does not measure delay, and the
repository does not claim physical implementation results.
For an offline summary of the design, flag equations, exhaustive verification,
and generic synthesis results, see the
[technical report](docs/synthesis_report.md).

## VLSI learning goals and scope

- Read a combinational `case` statement and understand how each opcode selects
  a datapath operation.
- Distinguish unsigned carry/borrow from signed overflow.
- Use a self-checking testbench and exhaustive input testing.
- Inspect operand, opcode, result, and flag changes in a waveform.

This repository demonstrates RTL design, functional simulation, and
technology-independent synthesis. It does not include an FPGA board wrapper,
pin constraints, technology-specific area/timing reports, or physical layout.
Those depend on the target board or technology library and should be added
only when your internship specifies a target.

## License

This project is released under the [MIT License](LICENSE).

## Possible next steps

1. Add a new operation and opcode, then extend the reference checks.
2. Map the RTL to your lab's FPGA/ASIC target and record the tool version,
   target, area, and timing assumptions.
3. If you have an FPGA board, add a separate top module and board-specific pin
   constraints.
