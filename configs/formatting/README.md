# Formatting

All Zig code uses `zig fmt` with the default style.

```bash
zig fmt src build.zig          # rewrite
zig fmt --check src build.zig  # check, used by CI
```

Shell scripts must pass `bash -n <file>`.
