# Security notes

- The tracer runs with the privileges of the app. It does not need root.
- Path containment is enforced in `src/path/prefix.zig`: `..` never leaves the
  rootfs, and paths that already start with the rootfs are rebuilt when they
  contain `..`.
- The loader validates the ELF header, program headers, alignment, and entry
  bounds before it maps an interpreter (`src/loader/layout.zig`,
  `src/loader/main.zig`).
- Patched binaries are written to a private sibling temp file, synced, and
  renamed into place; existing files are never edited in place.
- Report problems through the Security tab. See `.github/SECURITY/security.md`.
