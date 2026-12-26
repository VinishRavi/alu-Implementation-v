# alu-Implementation-v

A beginner-friendly 4-bit arithmetic logic unit (ALU) written in Verilog. This
small digital-design project demonstrates combinational logic, operation
selection, status flags, and simulation with a self-checking testbench.

## What the ALU does

The ALU takes two 4-bit inputs, `a` and `b`, and a 3-bit `opcode`. It produces
a 4-bit `result`, a `carry_or_borrow` status bit, and a `zero` flag.

| Opcode | Operation | `carry_or_borrow` |
|---|---|---|
| `000` | `a + b` | 1 when the 4-bit addition produces a carry |
| `001` | `a - b` | 1 when unsigned subtraction needs a borrow (`a < b`) |
| `010` | `a & b` | Always 0 |
| `011` | `a \| b` | Always 0 |
| `100` | `a ^ b` | Always 0 |
| `101` | `~a` | Always 0 |
| `110`, `111` | Reserved; result is 0 | 0 |

`zero` is 1 whenever `result` is `0000`. Arithmetic wraps to four result bits:
for example, `1111 + 0001` produces result `0000` with carry 1. The RTL uses
Verilog-2001 constructs and is suitable for synthesis.

## Project files

- `alu.v` — the synthesizable combinational ALU. Its `always @*` block selects
  an operation and assigns defaults so every output has a defined value.
- `alu_tb.v` — a simulation-only testbench. It applies directed examples to
  every operation, compares outputs with expected values, and reports a
  nonzero failure if any check fails. It also writes `alu_wave.vcd` for viewing
  signal changes.
- `README.md` — project explanation and commands for building and running it.

## Requirements

- [Icarus Verilog](https://steveicarus.github.io/iverilog/) to compile and run
  the testbench.
- [GTKWave](https://gtkwave.sourceforge.net/) (optional) to view the generated
  waveform.

On Windows, install Icarus Verilog and GTKWave using their official installers,
then open a new PowerShell or Command Prompt so the programs are available on
`PATH`. The Icarus Verilog Windows installer is available from the
[Windows downloads page](https://bleyer.org/icarus/). On Ubuntu or Debian,
install both tools with:

```sh
sudo apt update
sudo apt install iverilog gtkwave
```

Check that Icarus Verilog is available:

```sh
iverilog -V
```

## Run the simulation

From the project directory, compile the design and testbench:

```sh
iverilog -g2012 -Wall -o alu_tb.vvp alu.v alu_tb.v
```

The ALU RTL itself uses Verilog-2001; `-g2012` enables the testbench's `$fatal`
system task so a failed test returns an error status.

Run the testbench:

```sh
vvp alu_tb.vvp
```

The testbench prints a `PASS` line for each case and ends with:

```text
PASS: all 13 ALU tests passed.
```

It also creates `alu_wave.vcd` in the current directory. Open it with GTKWave:

```sh
gtkwave alu_wave.vcd
```

In GTKWave, select signals such as `a`, `b`, `opcode`, `result`,
`carry_or_borrow`, and `zero`, then add them to the waveform view.

## Concepts to explore next

1. Add a new operation and opcode, then add a matching test case.
2. Try exhaustive testing by iterating over all 4-bit input pairs for each
   opcode.
3. Learn how this combinational ALU can be used inside a clocked processor
   datapath.
4. If you have an FPGA board, create a separate top module to connect switches
   and LEDs, then add the board's pin constraints.

## License

This project is provided for learning and experimentation. Add a license if
you plan to redistribute or reuse the project.
