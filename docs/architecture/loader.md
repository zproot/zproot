# PT_INTERP loader

Android forbids executing files from app-writable directories (W^X). A dynamic
guest binary contains a `PT_INTERP` string naming its interpreter (for example
`/system/bin/linker64`). Android's linker refuses to load an interpreter outside
approved locations.

`zproot` handles this in two steps:

1. `src/exec/interp.zig` copies the guest executable to a sibling `.zproot`
   file via a temporary file and atomic `renameat`, replacing `PT_INTERP` with
   the staged `zproot-loader` path. If the new string does not fit in the
   original `p_filesz` slot, a page-aligned appended slot is used and the
   `PT_INTERP` program header is updated. Hard-link aliases are never modified
   in place.
2. The tracer rewrites the child's `envp` to include
   `ZPROOT_REAL_INTERP=<rootfs><PT_INTERP>`.

`src/loader/main.zig` is a freestanding, position-independent ELF entry point
staged in `nativeLibraryDir`. It:

- reads `ZPROOT_REAL_INTERP` from the initial stack,
- validates ELF32 or ELF64 header, class, endianness, `e_machine`, and program
  headers against the build architecture,
- reserves an anonymous mapping large enough for the interpreter's PT_LOAD
  span plus alignment slack,
- copies each PT_LOAD file image, leaves BSS zeroed, applies the union of
  segment permissions per page (W^X separation),
- updates `AT_BASE` in the auxiliary vector,
- switches stack and jumps to `bias + e_entry`.

Pre-patched binaries avoid runtime writes entirely: pass
`--patched <path> --loader <path>` so the tracer uses an already-patched
executable staged by the installer.
