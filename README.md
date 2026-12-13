# 5-Stage Pipelined RV32I Subset Core (SystemVerilog)

A 5-stage pipelined RV32I subset processor in SystemVerilog (`-g2012`), verified with Icarus Verilog (`iverilog` / `vvp`) and a Python assembler/hex generator (`sw/rv32i_encode.py`).

## Pipeline Architecture

```
 IF ──▶ ID ──▶ EX ──▶ MEM ──▶ WB
  ▲            ▲  ▲     │      │
  │            │  └─────┘      │   forwarding: EX/MEM → EX
  │            └───────────────┘   forwarding: MEM/WB → EX
  └── PC redirect + flush (branches and jumps resolve in EX)
```

- **Stages (`IF`, `ID`, `EX`, `MEM`, `WB`)**: Separated by registered pipeline stages (`rtl/pipe_regs.sv`) with stall and flush controls.
- **Forwarding & hazards** (`rtl/hazard_unit.sv`, `rtl/rv32i_core.sv`):
  - **EX-to-EX and MEM-to-EX forwarding**: Bypasses results from EX/MEM and MEM/WB into the EX inputs when `reg_write` is active and `rd != x0`.
  - **Load-use hazard**: 1-cycle stall (`pc_en = 0`, `if_id_stall = 1`) and `ID/EX` bubble insertion when an `LW` in `EX` feeds a dependent instruction in `ID`.
  - **Control hazards**: Branches and jumps resolve in `EX`, redirecting `PC` and flushing `IF/ID` and `ID/EX` on taken branches or jumps.
  - **Hardwired `x0`**: Writes targeting `x0` are ignored (`x0` always reads as 0).

## Supported Instruction Subset

- **R-type**: `ADD`, `SUB`, `SLL`, `SLT`, `SLTU`, `XOR`, `SRL`, `SRA`, `OR`, `AND`
- **I-type ALU**: `ADDI`, `SLTI`, `SLTIU`, `XORI`, `ORI`, `ANDI`, `SLLI`, `SRLI`, `SRAI`
- **Upper immediates**: `LUI`, `AUIPC`
- **Memory (word only)**: `LW`, `SW`
- **Control flow**: `BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU`, `JAL`, `JALR`

### Not implemented

- Byte and halfword loads/stores (`LB`, `LBU`, `SB`, `LH`, `LHU`, `SH`)
- System and CSR instructions
- Branch prediction (taken branches and jumps flush `IF/ID` and `ID/EX`)

## Results

| Test program / suite | Coverage | Status |
| --- | --- | --- |
| `prog_basic.hex` (`tb_imem`, `tb_rv32i_core`) | Instruction memory load, basic arithmetic and immediate execution | Pass |
| `prog_ctrl.hex` (`tb_branch_jump`) | Branch and jump control flow | Pass |
| `prog_branch_all.s` / `.hex` (`tb_branch_all`) | Signed and unsigned branches (`BLT`, `BGE`, `BLTU`, `BGEU`, `BNE`) | Pass |
| `prog_hazards.hex` (`tb_hazards`) | Forwarding, load-use stalls, `x0` zeroing | Pass |
| `prog_loop.s` / `.hex` | Labeled assembly loop and accumulation | Pass |
| Unit testbenches (`tb_pc_reg`, `tb_reg_file`, `tb_alu`, `tb_decode`, `tb_dmem`, `tb_pipe_regs`, `tb_hazard_unit`) | Module-level checks | Pass |

**Total: 5 program-level test suites and 7 unit testbenches, all passing.**

## Requirements

Icarus Verilog, Python 3, and `make`.

## Quick Start

```bash
# Generate hex files and run the simulation suite
make all

# Clean compiled simulation binaries (*.vvp) and waveforms (*.vcd)
make clean

# Assemble a custom .s file with labels into a .hex file
python3 sw/rv32i_encode.py tb/prog_branch_all.s -o tb/prog_branch_all.hex
```