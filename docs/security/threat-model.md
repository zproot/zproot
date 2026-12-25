# Threat model

## Trust boundary

`zproot` runs as the invoking unprivileged Linux/Android user. It is not a
sandbox against the guest: the guest can read any host path the user can read.
The tracer's job is to provide a coherent virtual root filesystem, not to grant
capabilities the host user does not have.

## Path escape protection

The primary security-relevant code is `src/path/prefix.zig`. Key invariants:

- rootfs must be absolute and normalized,
- passthrough matches on path-component boundaries (`/procx` is not `/proc`),
- guest paths containing `..` are normalized even if they start with the rootfs
  prefix,
- `build` clamps `..` at the rootfs root and rejects output buffer overflow,
- NUL bytes in inputs are rejected.

These invariants are fuzzed by `test/fuzz/fuzz_paths.py` and snapshotted by
`test/snapshots/check.py`.

## PT_INTERP staging

`src/exec/interp.zig` writes to a unique temporary sibling and atomically
renames it, never mutating hard-link aliases or the source binary in place.
Bounds are checked on program headers, file size, and interpreter length.

## Reporting

See `.github/SECURITY/SECURITY.md`.
