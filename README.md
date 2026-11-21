# Single-Cycle MIPS-Like Processor with Memory Interface

A 32-bit educational single-cycle CPU in modular Verilog, supporting ADD, SUB, AND, OR, signed SLT, ADDI, LW, SW, BEQ and J. It uses a separate asynchronous-read data-memory interface.

![Single-cycle processor architecture](docs/architecture.png)

This is a MIPS-like subset, not a complete MIPS32 implementation: arithmetic wraps; branch and jump delay slots, exceptions, interrupts and wait states are absent. Unsupported R-type function encodings are not guaranteed to be no-ops. The CPU and register file update on rising edges. The reference memory permits aligned byte addresses 0..1020, returns zero on invalid reads, ignores invalid writes and is not reset. Instruction addresses outside the 1 KiB instruction space alias. Synchronous FPGA block RAM requires a timing or architectural change.

## Run verification

Install Icarus Verilog and run from the project root:

```sh
mkdir -p results
iverilog -g2012 -Wall -s tb_mips -o /tmp/mips_sim rtl/*.v tb/tb_mips.v
vvp /tmp/mips_sim
```

The self-checking testbench loads `programs/test.hex` and `programs/array_sum.hex`, runs 25 checks and writes `results/mips.vcd`. The array-sum program adds 4, 7, -2 and 9 to produce 18 at byte address 16. The testbench initializes memories; its directed checks are not exhaustive. A saved log and waveform are in `results/`. GTKWave can open the VCD.

The optional CPU parameter `IMEM_FILE` initializes the instruction memory from a readmemh file where supported. Unspecified ROM words remain uninitialized; programs should not execute them.

## Phase II deliverables

- `rtl/`, `tb/`: modular CPU, reference memory and expanded testbench.
- `programs/`: instruction test and array-sum source and machine code.
- `results/`: simulation log, waveform and generic synthesis log.
- `synthesis/`: Yosys script and synthesis notes.
- `report/final_report.pdf`: final report. The individual contributions were marked as proposed in the earlier report and require team confirmation.
- `docs/architecture.png`: project design diagram.

For generic synthesis run `yosys -l results/synthesis.txt synthesis/synth.ys`. The recorded Yosys 0.71 result is 2,519 cells including five scope metadata cells for the CPU with the array-sum ROM; it excludes the separate data memory. These are not FPGA utilization, physical area, timing or frequency measurements. Target-specific synthesis and an FPGA demonstration remain future work.

The project team is Ravichandra Shinde, Sayooj S B, Satya Prakash, Shobhit Bararia and Siddharth Dangi. The repository's main branch contains the existing demonstration video.
