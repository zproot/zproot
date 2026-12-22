# Regression tests

One file per fixed bug, named `<area>-<short-name>.sh` or `.zig`. Each test
must fail before the fix and pass after it. Reference the bug in a comment.

Known areas to cover as they are fixed:

- Paths with `..` that try to look like an already-prefixed host path
- `openat2` and `statx` path arguments
- `execveat` envp index
- Trailing slash handling for directories
