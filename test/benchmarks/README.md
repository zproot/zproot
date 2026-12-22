# Benchmarks

No benchmark harness exists yet. When one is added, measure one of these:

- Syscalls per second for a static guest program under zproot versus native
- Cost of one path rewrite (read string, build path, write string, set reg)
- Loader start time for a dynamic binary

Record the host or device, kernel version, Zig version, and the exact command.
