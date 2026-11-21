# Single-Cycle MIPS Processor with Memory Interface

A 32-bit educational processor implemented in modular Verilog. The project demonstrates how a processor fetches and decodes instructions, performs arithmetic and logic, accesses memory, and changes program flow in a single-cycle datapath.

## Project objective

Design and verify a MIPS-like CPU that executes arithmetic, memory, branch and jump instructions. Each supported instruction is modeled to complete between successive rising clock edges, assuming instruction and data-memory reads are combinational. The project includes executable sample programs, a self-checking testbench, waveform and synthesis evidence, and a final report.

## Architecture

![Single-cycle MIPS processor architecture](docs/architecture.png)

The program counter addresses instruction memory. The control and ALU control units decode each instruction; the register file supplies operands, and the ALU performs an operation or calculates a byte address. Loads select memory data for register write-back, while stores send a register value to data memory. Next-PC logic selects sequential execution, a taken branch, or a jump.

The CPU exposes `mem_addr`, `mem_wdata`, `mem_we` and `mem_rdata`; the supplied data-memory module connects to that interface in the testbench. Reset synchronously clears the PC and register file, while data memory is preserved.

## Supported instructions

- **Arithmetic and logic:** `add`, `sub`, `and`, `or`, `slt` (signed).
- **Immediate:** `addi`.
- **Memory:** `lw`, `sw`.
- **Control flow:** `beq`, `j`.

Register zero always reads as zero and ignores writes. The implementation is a MIPS-like teaching subset rather than a complete MIPS32 processor. Arithmetic wraps; delay slots, exceptions, interrupts and memory wait states are absent. Unsupported R-type function encodings are not guaranteed to be no-ops.

## Repository contents

- [`rtl/`](rtl/) — modular processor, control, ALU, register file and reference memory.
- [`tb/tb_mips.v`](tb/tb_mips.v) — self-checking testbench.
- [`programs/`](programs/) — instruction test and array-sum assembly and machine-code files.
- [`results/`](results/) — simulation log, VCD waveform and generic synthesis log.
- [`synthesis/`](synthesis/) — Yosys script and synthesis notes.
- [`report/final_report.pdf`](report/final_report.pdf) — Phase II IEEE-style report.
- [`docs/architecture.png`](docs/architecture.png) — viewable architecture diagram.
- [`MCA_FINAL_VIDEO.mp4`](MCA_FINAL_VIDEO.mp4) — existing project demonstration video.

## Run the simulation

Install Icarus Verilog, then run from the repository root:

```sh
mkdir -p results
iverilog -g2012 -Wall -s tb_mips -o /tmp/mips_sim rtl/*.v tb/tb_mips.v
vvp /tmp/mips_sim
```

The testbench loads `programs/test.hex` and `programs/array_sum.hex`, checks results automatically and writes `results/mips.vcd`. Open the waveform in GTKWave:

```sh
gtkwave results/mips.vcd
```

The saved run reports **25 checks passed, zero failures**. These cover the supported instructions, register-zero protection, taken and untaken branches, a backward loop, invalid memory accesses and reset behavior. The array-sum program adds `4`, `7`, `-2` and `9`, storing **18** at byte address `16`. Directed checks provide evidence for these cases; they are not exhaustive verification.

## Memory and program loading

The reference data memory supports aligned byte addresses from `0` through `1020`. Invalid reads return zero and invalid writes are ignored. Instruction memory contains 256 words and indexes PC bits `9:2`, so instruction addresses outside its 1 KiB range alias.

The optional `IMEM_FILE` CPU parameter initializes instruction memory from a `$readmemh` file where supported. Unspecified ROM words remain uninitialized and should not be executed. A memory with synchronous reads, such as typical FPGA block RAM, requires a timing or architectural change.

## Synthesis and current status

Run generic Yosys synthesis from the repository root:

```sh
yosys -l results/synthesis.txt synthesis/synth.ys
```

The recorded Yosys 0.71 run reports **2,519 cells**, including five scope metadata cells, for the CPU initialized with the array-sum program. The separate data-memory module is excluded. These generic, program-dependent counts are not FPGA utilization, physical area, timing or maximum-frequency measurements. Target-specific synthesis and an FPGA demonstration remain future work.

## Team

Ravichandra Shinde, Sayooj S B, Satya Prakash, Shobhit Bararia and Siddharth Dangi. The individual contribution assignments in the prior report were proposed and should be confirmed by the team before submission.
