# syscall-table-gen

The tables used by the tracer live in `src/syscall/numbers.zig` (path
syscalls) and `native/arch/aarch64.zig` (full aarch64 table).

A generator is planned that reads the Linux uapi headers:

- `arch/arm64/include/asm/unistd.h` (aarch64)
- `arch/x86/entry/syscalls/syscall_64.tbl` (x86_64)

Until then, update both files by hand from those headers and run
`zig build test`. Never generate the table from a proot or termux source.
