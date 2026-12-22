# Unit tests

Unit tests live next to the code they test and are compiled by `zig build test`:

| Source | Covered behavior |
|--------|------------------|
| `src/path/prefix.zig` | Rootfs normalization, passthrough, `build`, traversal clamping |
| `src/exec/interp.zig` | ELF header validation, `PT_INTERP` search and patching |
| `src/loader/layout.zig` | Load-bias alignment and overflow checks |

Add new tests as `test "<name>"` blocks in the source file, then list the file
in the `test` step in `build.zig` if it is new.
