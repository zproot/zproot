# Archived patches

`0001-four-abi-elf-loader.patch` records the ELF32/ELF64 PT_INTERP loader
extension from the pinned base commit `5e61d4d` to the current four-ABI
`src/loader/main.zig`. It is already applied on `master` and is kept only as a
reviewable design record:

```bash
patch -p1 --dry-run < patches/archived/0001-four-abi-elf-loader.patch
```

Do not apply archived patches to current `master`.
