# Fixtures

Small, reproducible inputs for tests:

- Tiny static binaries built from `examples/` with `zig cc -static`
- A minimal rootfs tree containing `bin/`, `etc/os-release` and `tmp/`
- Hand-built ELF header and program header byte arrays for `src/exec/interp.zig`

Do not copy fixtures, test programs or expected output from GPL projects.
Generate them from the ELF specification and the Linux man pages.
