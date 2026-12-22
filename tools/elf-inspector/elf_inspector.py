#!/usr/bin/env python3
"""Print ELF64 header fields, PT_LOAD ranges and PT_INTERP."""
import struct
import sys

EHDR = struct.Struct("<16sHHIQQQIHHHHHH")
PHDR = struct.Struct("<IIQQQQQQ")
PT_LOAD, PT_INTERP = 1, 3


def inspect(path):
    with open(path, "rb") as f:
        data = f.read()
    if len(data) < EHDR.size or data[:4] != b"\x7fELF" or data[4] != 2:
        raise ValueError("not an ELF64 file")
    e = EHDR.unpack_from(data, 0)
    e_type, e_machine, e_entry, e_phoff = e[1], e[2], e[4], e[5]
    e_phentsize, e_phnum = e[9], e[10]
    print(f"file:      {path}")
    print(f"type:      {e_type}  machine: {e_machine}  entry: 0x{e_entry:x}")
    for i in range(e_phnum):
        off = e_phoff + i * e_phentsize
        if off + PHDR.size > len(data):
            break
        p_type, p_flags, p_offset, p_vaddr, _, p_filesz, p_memsz, p_align = PHDR.unpack_from(data, off)
        if p_type == PT_LOAD:
            print(f"PT_LOAD    vaddr=0x{p_vaddr:x} filesz=0x{p_filesz:x} memsz=0x{p_memsz:x} flags={p_flags} align=0x{p_align:x}")
        elif p_type == PT_INTERP:
            name = data[p_offset:p_offset + p_filesz].split(b"\0", 1)[0]
            print(f"PT_INTERP  {name.decode('utf-8', 'replace')}")


def main():
    if len(sys.argv) < 2:
        print("usage: elf_inspector.py <elf64-file>", file=sys.stderr)
        return 2
    for p in sys.argv[1:]:
        try:
            inspect(p)
        except (OSError, ValueError) as err:
            print(f"{p}: {err}", file=sys.stderr)
            return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
