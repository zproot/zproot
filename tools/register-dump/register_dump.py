#!/usr/bin/env python3
"""Decode a raw Linux ptrace register dump into syscall number and arguments.

Input is a little-endian binary dump of user_regs_struct (x86_64) or
user_pt_regs (aarch64), e.g. captured with PTRACE_GETREGS / PTRACE_GETREGSET.
"""
import struct
import sys
from pathlib import Path

X86_64_LAYOUT = [
    "r15", "r14", "r13", "r12", "rbp", "rbx", "r11", "r10",
    "r9", "r8", "rax", "rcx", "rdx", "rsi", "rdi", "orig_rax",
    "rip", "cs", "eflags", "rsp", "ss", "fs_base", "gs_base", "ds", "es", "fs", "gs",
]
AARCH64_LAYOUT = [f"x{i}" for i in range(31)] + ["sp", "pc", "pstate"]


def decode(arch: str, raw: bytes) -> dict:
    layout = X86_64_LAYOUT if arch == "x86_64" else AARCH64_LAYOUT
    expected = 8 * len(layout)
    if len(raw) != expected:
        raise ValueError(f"{arch} register dump must be {expected} bytes, got {len(raw)}")
    regs = dict(zip(layout, struct.unpack("<" + "Q" * len(layout), raw)))
    if arch == "x86_64":
        regs["syscall"] = regs["orig_rax"]
        regs["args"] = [regs[k] for k in ("rdi", "rsi", "rdx", "r10", "r8", "r9")]
        regs["sp"] = regs["rsp"]
        regs["pc"] = regs["rip"]
    else:
        regs["syscall"] = regs["x8"]
        regs["args"] = [regs[f"x{i}"] for i in range(6)]
    return regs


def main() -> int:
    if len(sys.argv) != 3 or sys.argv[1] not in ("x86_64", "aarch64"):
        print(f"usage: {sys.argv[0]} <x86_64|aarch64> <regs.bin>", file=sys.stderr)
        return 2
    try:
        regs = decode(sys.argv[1], Path(sys.argv[2]).read_bytes())
    except ValueError as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 1
    print(f"syscall={regs['syscall']} sp=0x{regs['sp']:x} pc=0x{regs['pc']:x}")
    for i, arg in enumerate(regs["args"]):
        print(f"  arg[{i}] = 0x{arg:x} ({arg})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
