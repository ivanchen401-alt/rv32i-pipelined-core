#!/usr/bin/env python3
"""RV32I instruction encoders and lightweight assembler/hex generator."""

import argparse
import re
import sys


def encode_r(funct7: int, rs2: int, rs1: int, funct3: int, rd: int, opcode: int) -> int:
    return (
        ((funct7 & 0x7F) << 25)
        | ((rs2 & 0x1F) << 20)
        | ((rs1 & 0x1F) << 15)
        | ((funct3 & 0x7) << 12)
        | ((rd & 0x1F) << 7)
        | (opcode & 0x7F)
    )


def encode_i(imm: int, rs1: int, funct3: int, rd: int, opcode: int) -> int:
    return (
        ((imm & 0xFFF) << 20)
        | ((rs1 & 0x1F) << 15)
        | ((funct3 & 0x7) << 12)
        | ((rd & 0x1F) << 7)
        | (opcode & 0x7F)
    )


def encode_s(imm: int, rs2: int, rs1: int, funct3: int, opcode: int = 0b0100011) -> int:
    imm12 = imm & 0xFFF
    hi = (imm12 >> 5) & 0x7F
    lo = imm12 & 0x1F
    return (
        (hi << 25)
        | ((rs2 & 0x1F) << 20)
        | ((rs1 & 0x1F) << 15)
        | ((funct3 & 0x7) << 12)
        | (lo << 7)
        | (opcode & 0x7F)
    )


def encode_b(imm: int, rs2: int, rs1: int, funct3: int, opcode: int = 0b1100011) -> int:
    val = imm & 0x1FFF
    b12 = (val >> 12) & 0x1
    b10_5 = (val >> 5) & 0x3F
    b4_1 = (val >> 1) & 0xF
    b11 = (val >> 11) & 0x1
    return (
        (b12 << 31)
        | (b10_5 << 25)
        | ((rs2 & 0x1F) << 20)
        | ((rs1 & 0x1F) << 15)
        | ((funct3 & 0x7) << 12)
        | (b4_1 << 8)
        | (b11 << 7)
        | (opcode & 0x7F)
    )


def encode_u(imm20: int, rd: int, opcode: int) -> int:
    return ((imm20 & 0xFFFFF) << 12) | ((rd & 0x1F) << 7) | (opcode & 0x7F)


def encode_j(imm: int, rd: int, opcode: int = 0b1101111) -> int:
    val = imm & 0x1FFFFF
    b20 = (val >> 20) & 0x1
    b10_1 = (val >> 1) & 0x3FF
    b11 = (val >> 11) & 0x1
    b19_12 = (val >> 12) & 0xFF
    return (
        (b20 << 31)
        | (b19_12 << 12)
        | (b11 << 20)
        | (b10_1 << 21)
        | ((rd & 0x1F) << 7)
        | (opcode & 0x7F)
    )


def addi(rd: int, rs1: int, imm: int) -> int:
    return encode_i(imm, rs1, 0b000, rd, 0b0010011)


def add(rd: int, rs1: int, rs2: int) -> int:
    return encode_r(0b0000000, rs2, rs1, 0b000, rd, 0b0110011)


def sub(rd: int, rs1: int, rs2: int) -> int:
    return encode_r(0b0100000, rs2, rs1, 0b000, rd, 0b0110011)


def lw(rd: int, rs1: int, imm: int) -> int:
    return encode_i(imm, rs1, 0b010, rd, 0b0000011)


def sw(rs2: int, rs1: int, imm: int) -> int:
    return encode_s(imm, rs2, rs1, 0b010, 0b0100011)


def beq(rs1: int, rs2: int, imm: int) -> int:
    return encode_b(imm, rs2, rs1, 0b000, 0b1100011)


def bne(rs1: int, rs2: int, imm: int) -> int:
    return encode_b(imm, rs2, rs1, 0b001, 0b1100011)


def jal(rd: int, imm: int) -> int:
    return encode_j(imm, rd, 0b1101111)


def jalr(rd: int, rs1: int, imm: int) -> int:
    return encode_i(imm, rs1, 0b000, rd, 0b1100111)


def lui(rd: int, imm20: int) -> int:
    return encode_u(imm20, rd, 0b0110111)


def auipc(rd: int, imm20: int) -> int:
    return encode_u(imm20, rd, 0b0010111)


def parse_reg(tok: str) -> int:
    tok = tok.strip().rstrip(",")
    abi = {
        "zero": 0, "ra": 1, "sp": 2, "gp": 3, "tp": 4,
        "t0": 5, "t1": 6, "t2": 7,
        "s0": 8, "fp": 8, "s1": 9,
        "a0": 10, "a1": 11, "a2": 12, "a3": 13, "a4": 14, "a5": 15, "a6": 16, "a7": 17,
        "s2": 18, "s3": 19, "s4": 20, "s5": 21, "s6": 22, "s7": 23, "s8": 24, "s9": 25, "s10": 26, "s11": 27,
        "t3": 28, "t4": 29, "t5": 30, "t6": 31,
    }
    if tok in abi:
        return abi[tok]
    if tok.startswith("x") and tok[1:].isdigit():
        val = int(tok[1:])
        if 0 <= val <= 31:
            return val
    raise ValueError(f"Invalid register: {tok}")


def parse_imm(tok: str, labels: dict[str, int] | None = None, pc: int = 0) -> int:
    tok = tok.strip().rstrip(",")
    if labels is not None and tok in labels:
        return labels[tok] - pc
    return int(tok, 0)


def parse_mem_op(tok: str) -> tuple[int, int]:
    m = re.fullmatch(r"\s*([^\s()]+)\s*\(\s*([^()\s]+)\s*\)\s*", tok.rstrip(","))
    if not m:
        raise ValueError(f"Invalid memory operand: {tok}")
    return int(m.group(1), 0), parse_reg(m.group(2))


def tokenize_line(line: str) -> list[str]:
    line = line.split("#", 1)[0].split("//", 1)[0].strip()
    if not line:
        return []
    return [p for p in re.split(r"[\s,]+", line) if p]


def assemble(lines: list[str]) -> list[int]:
    items: list[tuple[int, list[str]]] = []
    labels: dict[str, int] = {}
    pc = 0

    for raw in lines:
        toks = tokenize_line(raw)
        if not toks:
            continue
        while toks and toks[0].endswith(":"):
            labels[toks[0][:-1]] = pc
            toks = toks[1:]
        if toks:
            items.append((pc, toks))
            pc += 4

    r_map = {
        "add":  (0x00, 0x0),
        "sub":  (0x20, 0x0),
        "sll":  (0x00, 0x1),
        "slt":  (0x00, 0x2),
        "sltu": (0x00, 0x3),
        "xor":  (0x00, 0x4),
        "srl":  (0x00, 0x5),
        "sra":  (0x20, 0x5),
        "or":   (0x00, 0x6),
        "and":  (0x00, 0x7),
    }
    b_map = {
        "beq":  0x0,
        "bne":  0x1,
        "blt":  0x4,
        "bge":  0x5,
        "bltu": 0x6,
        "bgeu": 0x7,
    }

    words: list[int] = []
    for cur_pc, toks in items:
        op = toks[0].lower()
        args = toks[1:]

        if op == "nop":
            words.append(addi(0, 0, 0))
        elif op in r_map:
            f7, f3 = r_map[op]
            words.append(encode_r(f7, parse_reg(args[2]), parse_reg(args[1]), f3, parse_reg(args[0]), 0x33))
        elif op in ("addi", "slti", "sltiu", "xori", "ori", "andi"):
            f3_map = {"addi": 0x0, "slti": 0x2, "sltiu": 0x3, "xori": 0x4, "ori": 0x6, "andi": 0x7}
            words.append(encode_i(parse_imm(args[2], labels, cur_pc), parse_reg(args[1]), f3_map[op], parse_reg(args[0]), 0x13))
        elif op in ("slli", "srli", "srai"):
            shamt = parse_imm(args[2]) & 0x1F
            f7 = 0x20 if op == "srai" else 0x00
            f3 = 0x1 if op == "slli" else 0x5
            words.append(encode_i((f7 << 5) | shamt, parse_reg(args[1]), f3, parse_reg(args[0]), 0x13))
        elif op == "lw":
            off, rs1 = parse_mem_op(" ".join(args[1:]))
            words.append(lw(parse_reg(args[0]), rs1, off))
        elif op == "sw":
            off, rs1 = parse_mem_op(" ".join(args[1:]))
            words.append(sw(parse_reg(args[0]), rs1, off))
        elif op in b_map:
            rel = parse_imm(args[2], labels, cur_pc)
            words.append(encode_b(rel, parse_reg(args[1]), parse_reg(args[0]), b_map[op], 0x63))
        elif op == "jal":
            rel = parse_imm(args[1], labels, cur_pc)
            words.append(jal(parse_reg(args[0]), rel))
        elif op == "jalr":
            words.append(jalr(parse_reg(args[0]), parse_reg(args[1]), parse_imm(args[2], labels, cur_pc)))
        elif op == "lui":
            words.append(lui(parse_reg(args[0]), parse_imm(args[1], labels, cur_pc)))
        elif op == "auipc":
            words.append(auipc(parse_reg(args[0]), parse_imm(args[1], labels, cur_pc)))
        else:
            raise ValueError(f"Unsupported instruction: {op}")

    return words


def write_hex(path: str, words: list[int]) -> None:
    with open(path, "w", encoding="utf-8") as f:
        for word in words:
            f.write(f"{word:08x}\n")


def main() -> int:
    ap = argparse.ArgumentParser(description="RV32I encoder / assembler")
    ap.add_argument("input_asm", nargs="?", help="Optional assembly file (.s)")
    ap.add_argument("-o", "--output", help="Output hex file (.hex)")
    args = ap.parse_args()

    try:
        if args.input_asm is None:
            program = [
                addi(1, 0, 5),
                addi(2, 0, 10),
                add(3, 1, 2),
                sub(4, 3, 1),
            ]
            out_path = args.output or "tb/prog_basic.hex"
            write_hex(out_path, program)
            print(f"Wrote {out_path}")
        else:
            if not args.output:
                raise ValueError("-o/--output is required when assembling an .s file")
            with open(args.input_asm, "r", encoding="utf-8") as f:
                words = assemble(f.readlines())
            write_hex(args.output, words)
            print(f"Assembled {len(words)} words -> {args.output}")
    except Exception as exc:
        print(f"Error: {exc}", file=sys.stderr)
        return 1

    return 0


if __name__ == "__main__":
    raise SystemExit(main())