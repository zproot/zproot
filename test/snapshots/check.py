#!/usr/bin/env python3
"""Verify path translation output against a golden snapshot."""
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
EXE = ROOT / "zig-out" / "bin" / "path_driver"
CASES = HERE / "path_cases.txt"
EXPECTED = HERE / "path_expected.txt"


def main() -> int:
    subprocess.run(["zig", "build", "path-driver"], cwd=ROOT, check=True)
    cases = CASES.read_text().splitlines()
    proc = subprocess.run([str(EXE)], input="\n".join(cases) + "\n", text=True, capture_output=True, check=True)
    actual = proc.stdout
    if not EXPECTED.exists():
        EXPECTED.write_text(actual)
        print(f"snapshot initialized: {EXPECTED.name} ({len(cases)} cases)")
        return 0
    expected = EXPECTED.read_text()
    if actual != expected:
        print("snapshot mismatch:\n" + actual, file=sys.stderr)
        return 1
    print(f"snapshot passed ({len(cases)} cases)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
