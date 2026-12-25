#!/usr/bin/env python3
"""Summarize zproot syscall trace logs.

Reads lines like:
  INF syscall nr=56
  INF   path=/etc/passwd
and prints the most frequent syscalls and the distinct rewritten paths.
"""
import collections
import re
import sys
from pathlib import Path

NR_RE = re.compile(r"syscall nr=(\d+)")
PATH_RE = re.compile(r"path=(\S+)")
PATCH_RE = re.compile(r"execve: patched (\S+) interp=(\S+)")


def main() -> int:
    if len(sys.argv) != 2:
        print(f"usage: {sys.argv[0]} <trace.log>", file=sys.stderr)
        return 2
    counters: collections.Counter[int] = collections.Counter()
    paths: collections.Counter[str] = collections.Counter()
    patched: list[tuple[str, str]] = []
    for line in Path(sys.argv[1]).read_text(errors="replace").splitlines():
        if m := NR_RE.search(line):
            counters[int(m.group(1))] += 1
        elif m := PATCH_RE.search(line):
            patched.append((m.group(1), m.group(2)))
        elif m := PATH_RE.search(line):
            paths[m.group(1)] += 1

    print(f"total syscalls: {sum(counters.values())}")
    print("top syscall numbers:")
    for nr, count in counters.most_common(10):
        print(f"  nr={nr}: {count}")
    print(f"distinct paths: {len(paths)}")
    for path, count in paths.most_common(10):
        print(f"  {path}: {count}")
    print(f"patched execve calls: {len(patched)}")
    for path, interp in patched[:10]:
        print(f"  {path} -> {interp}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
