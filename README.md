# 5-Stage Pipelined RV32I RISC-V Core (SystemVerilog)

A 5-stage pipelined RV32I processor implemented in SystemVerilog (`-g2012`) and verified with Icarus Verilog (`iverilog` / `vvp`) and a lightweight Python assembler/hex generator.

## Pipeline & Microarchitecture

- **Stages (`IF`, `ID`, `EX`, `MEM`, `WB`)**: Separated by registered pipeline stages (`rtl/pipe_regs.sv`) with stall and flush controls.
- **Supported Instructions**:
  - Arithmetic & logic: `ADD`, `SUB`, `ADDI`, `SLT`, `SLTI`, `SLTU`, `SLTIU`, `XOR`, `XORI`, `OR`, `ORI`, `AND`, `ANDI`, `SLL`, `SLLI`, `SRL`, `SRLI`, `SRA`, `SRAI`
  - Upper immediates: `LUI`, `AUIPC`
  - Memory (word): `LW`, `SW`
  - Control flow: `BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU`, `JAL`, `JALR`
- **Hazard Handling**:
  - **Data forwarding (`rtl/hazard_unit.sv`, `rtl/rv32i_core.sv`)**: EX-to-EX and MEM-to-EX forwarding paths, with `x0` writes suppressed.
  - **Load-use hazard**: 1-cycle stall (`pc_en = 0`, `if_id_stall = 1`) and `ID/EX` bubble insertion when an `LW` in `EX` feeds a dependent instruction in `ID`.
  - **Control hazards**: Branch comparisons and jump targets resolve in `EX`, redirecting `PC` and flushing `IF/ID` and `ID/EX` on taken branches or jumps.

## Usage

```bash
# Assemble test programs and run the simulation suite
make all

# Clean compiled simulation binaries (*.vvp) and waveforms (*.vcd)
make clean
```

Assemble custom assembly files with labels using `sw/rv32i_encode.py`:

```bash
python3 sw/rv32i_encode.py tb/prog_loop.s -o tb/prog_loop.hex
```
