#!/usr/bin/env python3
"""Report the machine and ELF type of a binary, like `file` for zproot targets."""
import struct
import sys

MACHINES = {62: "x86_64", 183: "aarch64"}
TYPES = {2: "EXEC", 3: "DYN (PIE)"}


def describe(path):
    with open(path, "rb") as f:
        head = f.read(20)
    if len(head) < 20 or head[:4] != b"\x7fELF":
        return f"{path}: not ELF"
    if head[4] != 2:
        return f"{path}: ELF32 (not supported by zproot)"
    e_type = struct.unpack_from("<H", head, 16)[0]
    e_machine = struct.unpack_from("<H", head, 18)[0]
    return f"{path}: ELF64 {TYPES.get(e_type, e_type)} {MACHINES.get(e_machine, e_machine)}"


def main():
    if len(sys.argv) < 2:
        print("usage: binary_inspector.py <file>...", file=sys.stderr)
        return 2
    rc = 0
    for p in sys.argv[1:]:
        try:
            print(describe(p))
        except OSError as err:
            print(f"{p}: {err}", file=sys.stderr)
            rc = 1
    return rc


if __name__ == "__main__":
    sys.exit(main())
