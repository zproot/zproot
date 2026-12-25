#!/usr/bin/env python3
"""Scan an ELF64 binary for syscall trap instructions (x86_64 syscall / aarch64 svc #0).

This is intentionally a focused tracer-debugging utility rather than a full
disassembler: it locates syscall instruction sites so breakpoints or tracing
checks can be placed without external dependencies.
"""
import struct
import sys
from pathlib import Path

SYSCALL_OPCODES = {
    "x86_64": (
        {"machine": 0x3E, "pattern": b"\x0f\x05", "name": "syscall"},
    ),
    "aarch64": (
        {"machine": 0xB7, "pattern": struct.pack("<I", 0xD4000001), "name": "svc #0"},
    ),
}


def main() -> int:
    if len(sys.argv) != 2:
        print(f"usage: {sys.argv[0]} <elf64>", file=sys.stderr)
        return 2
    data = Path(sys.argv[1]).read_bytes()
    if len(data) < 64 or data[:4] != b"\x7fELF" or data[4] != 2:
        print("not an ELF64 file", file=sys.stderr)
        return 1
    machine = struct.unpack_from("<H", data, 18)[0]
    entries = [e for group in SYSCALL_OPCODES.values() for e in group if e["machine"] == machine]
    if not entries:
        print(f"unsupported ELF machine {machine:#x}", file=sys.stderr)
        return 1
    spec = entries[0]
    pattern = spec["pattern"]

    e_phoff = struct.unpack_from("<Q", data, 32)[0]
    e_phentsize, e_phnum = struct.unpack_from("<HH", data, 54)
    hits = 0
    for i in range(e_phnum):
        off = e_phoff + i * e_phentsize
        if off + 56 > len(data):
            break
        p_type, _, p_offset, _, _, p_filesz, _, _ = struct.unpack_from("<IIQQQQQQ", data, off)
        if p_type != 1:  # PT_LOAD
            continue
        segment = data[p_offset : p_offset + p_filesz]
        idx = segment.find(pattern)
        while idx != -1:
            print(f"0x{p_offset + idx:x}: {spec['name']}")
            hits += 1
            idx = segment.find(pattern, idx + 1)
    print(f"found {hits} {spec['name']} sites")
    return 0


if __name__ == "__main__":
    sys.exit(main())
