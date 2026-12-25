#!/usr/bin/env python3
"""Randomized invariant checks for the guest-to-host path translator."""
import random
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ROOTFS = "/data/rootfs"
COMPONENTS = ["a", "b", "etc", "..", ".", "proc", "data", "rootfs", "x" * 120]


def random_path(rng: random.Random) -> str:
    depth = rng.randint(0, 8)
    parts = [rng.choice(COMPONENTS) for _ in range(depth)]
    prefix = "/" if rng.random() < 0.9 else "relative/"
    sep = rng.choice(["/", "//", "/./", "/../"])
    path = prefix + sep.join(parts)
    if rng.random() < 0.25:
        path += rng.choice(["/", "/.", "/.."])
    return path


def main() -> int:
    exe = ROOT / "zig-out" / "bin" / "path_driver"
    subprocess.run(["zig", "build", "path-driver"], cwd=ROOT, check=True)

    rng = random.Random(20261219)
    cases = [random_path(rng) for _ in range(400)]
    cases += [
        "/a//./b/../c",
        "/../../etc/passwd",
        "/data/rootfs/../etc",
        "/",
        "//",
        "///a/./b",
        "/a//./b",
        "/a/b",
    ]
    proc = subprocess.run(
        [str(exe)],
        input="\n".join(cases) + "\n",
        text=True,
        capture_output=True,
        check=True,
    )
    results = {}
    for line in proc.stdout.splitlines():
        src, sep, dst = line.rpartition(" => ")
        assert sep, f"malformed driver output: {line!r}"
        results[src] = dst

    for case in cases:
        out = results[case]
        if out == "REJECT":
            continue
        if not out.startswith(ROOTFS):
            raise AssertionError(f"escaped rootfs: {case!r} -> {out!r}")
        if out != "/" and "//" in out:
            raise AssertionError(f"unexpected empty component: {case!r} -> {out!r}")
        # Resolve in-root '..' components as the kernel would; no prefix may
        # ever pop above the rootfs root.
        depth = 0
        for part in out[len(ROOTFS):].split("/"):
            if part == "..":
                if depth == 0:
                    raise AssertionError(f"traversal above rootfs: {case!r} -> {out!r}")
                depth -= 1
            elif part and part != ".":
                depth += 1

    assert results["/a//./b"] == results["/a/b"]
    assert results["/../../etc/passwd"] == ROOTFS + "/etc/passwd"
    # Paths spelling the rootfs prefix but containing '..' are treated as guest
    # paths; in-root '..' is left for the kernel with traversal clamped at rootfs.
    assert results["/data/rootfs/../etc"] == ROOTFS + "/data/rootfs/../etc"
    print(f"fuzz_paths: {len(cases)} cases passed")
    return 0


if __name__ == "__main__":
    sys.exit(main())
