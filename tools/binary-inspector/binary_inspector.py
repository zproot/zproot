#!/usr/bin/env python3
"""Inspect an ELF, PE, or Mach-O binary for format, machine, and interpreter."""
import struct
import sys
from pathlib import Path

ELF_MACHINES = {0x3E: "x86_64", 0xB7: "aarch64", 0x28: "arm", 0x03: "x86"}
PE_MACHINES = {0x8664: "x86_64", 0xAA64: "aarch64", 0x01C0: "arm", 0x014C: "x86"}
MACHO_MACHINES = {
    0x01000007: "x86_64",
    0x0100000C: "aarch64",
    0x0000000C: "arm",
    0x00000007: "x86",
}


def inspect_elf(data: bytes) -> dict:
    if len(data) < 64 or data[:4] != b"\x7fELF":
        raise ValueError("truncated ELF")
    is64 = data[4] == 2
    endian = "<" if data[5] == 1 else ">"
    machine = struct.unpack_from(endian + "H", data, 18)[0]
    info = {"format": "ELF64" if is64 else "ELF32", "machine": ELF_MACHINES.get(machine, hex(machine))}
    if not is64:
        return info
    e_type, _, _, e_entry, e_phoff, _, _, _, e_phentsize, e_phnum = struct.unpack_from(
        endian + "HHIQQQIHHH", data, 16
    )
    info["type"] = e_type
    info["entry"] = hex(e_entry)
    for i in range(e_phnum):
        off = e_phoff + i * e_phentsize
        if off + 56 > len(data):
            break
        p_type, _, p_offset, _, _, p_filesz, _, _ = struct.unpack_from(endian + "IIQQQQQQ", data, off)
        if p_type == 3 and 0 < p_filesz <= 1024:
            interp = data[p_offset : p_offset + p_filesz].rstrip(b"\x00")
            info["interpreter"] = interp.decode("utf-8", "replace")
    return info


def inspect_pe(data: bytes) -> dict:
    if len(data) < 0x40 or data[:2] != b"MZ":
        raise ValueError("truncated PE")
    pe_off = struct.unpack_from("<I", data, 0x3C)[0]
    if pe_off + 24 > len(data) or data[pe_off : pe_off + 4] != b"PE\x00\x00":
        raise ValueError("missing PE signature")
    machine = struct.unpack_from("<H", data, pe_off + 4)[0]
    return {"format": "PE", "machine": PE_MACHINES.get(machine, hex(machine))}


def inspect_macho(data: bytes) -> dict:
    magic = data[:4]
    if magic in (b"\xcf\xfa\xed\xfe", b"\xce\xfa\xed\xfe"):
        endian = "<"
    elif magic in (b"\xfe\xed\xfa\xcf", b"\xfe\xed\xfa\xce"):
        endian = ">"
    else:
        raise ValueError("not Mach-O")
    machine = struct.unpack_from(endian + "I", data, 4)[0]
    return {"format": "Mach-O", "machine": MACHO_MACHINES.get(machine, hex(machine))}


def main() -> int:
    if len(sys.argv) != 2:
        print(f"usage: {sys.argv[0]} <binary>", file=sys.stderr)
        return 2
    data = Path(sys.argv[1]).read_bytes()
    for inspector in (inspect_elf, inspect_pe, inspect_macho):
        try:
            result = inspector(data)
            for key, value in result.items():
                print(f"{key}: {value}")
            return 0
        except ValueError:
            continue
    print("unknown binary format", file=sys.stderr)
    return 1


if __name__ == "__main__":
    sys.exit(main())
