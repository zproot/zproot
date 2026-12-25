# Path translation design

Security invariant: **no rewritten path may resolve outside the rootfs root**
unless the guest explicitly referenced a passthrough root.

## Normalization

`path.setRootfs(root)` accepts only absolute paths without NUL, `.`, `..`, or
repeated slashes, and strips trailing slashes. `path.build(out, guest_path)`
copies the rootfs prefix and walks guest components:

- repeated `/` and `.` are dropped,
- `..` pops one tracked depth component; at depth 0 it is dropped (clamped),
- a trailing `/` or `/.` or `/..` preserves a trailing slash on the output,
- output is NUL-terminated and bounded by the caller's buffer.

## Passthrough and confinement

`shouldPrefix(path)` returns false for relative paths, paths already under the
rootfs (on a component boundary), and the passthrough roots. Importantly, if a
path contains a `..` component it is treated as a guest path even when it
spells the rootfs prefix, preventing
`/data/rootfs/../etc` from bypassing normalization.

## Verification

- `test/unit/path_edge_test.zig` and `src/path/prefix.zig` unit tests
- `test/fuzz/path_driver.zig` + `fuzz_paths.py` (400 randomized paths + edge cases)
- `test/snapshots/check.py` golden outputs in `path_expected.txt`
- `test/benchmarks/path_bench.zig` throughput measurement
