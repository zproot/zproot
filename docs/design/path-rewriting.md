# Path rewriting

`src/path/prefix.zig` turns an absolute guest path into a host path.

## Rules

- Only absolute paths are rewritten. Relative paths are left to the kernel
  and resolved against the guest current directory.
- Paths under `/proc`, `/sys`, `/dev`, `/system`, `/apex`, `/vendor` and
  `/linkerconfig` pass through unchanged.
- Paths already inside the rootfs pass through unchanged, unless they contain
  a `..` component. Such paths are rebuilt so they cannot escape the rootfs.
- `.` and repeated `/` are removed.
- `..` never moves above the rootfs. A leading `/..` clamps to the rootfs; an
  in-root `..` is kept for the kernel to resolve.
- A trailing `/`, `/.` or `/..` keeps the trailing slash.
- The new string goes into the tracee stack below `sp`, via
  `memory_write.cstring`, and the path register is updated with
  `regs.setArg`.

## Scratch space

The tracer writes the new path at `sp - 8192`. The envp pointer array for
`execve` goes at `sp - 65536`. Both areas are in the red zone of the stopped
tracee and are not mapped for the tracee to use.
