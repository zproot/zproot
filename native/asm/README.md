# Shared assembly

Cross-architecture assembly helpers live here when both `aarch64` and
`x86_64` need them. Today each loader uses inline `asm` in
`src/loader/main.zig`, so this folder has no `.S` files.

Rules for assembly added here:

- No libc calls.
- Keep stack alignment at 16 bytes at every call boundary.
- Document the input and output registers in a comment block.
