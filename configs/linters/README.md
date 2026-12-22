# Linters

No external linter is required. The checks are:

- `zig fmt --check src build.zig` for formatting
- `zig build test` to compile all sources and run unit tests
- `bash -n` for shell scripts

Run them with `bash scripts/lint/lint.sh`.
