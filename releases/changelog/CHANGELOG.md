# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versions follow
Semantic Versioning.

## [Unreleased]

### Added
- Four-ABI Linux/Android support (`aarch64`, `arm`, `x86_64`, `x86`) including
  ELF32 PT_INTERP loading and per-ABI ptrace register layouts.
- `--patched` option for pre-patched guest executables and exit-status
  propagation from the traced child.
- Matrix-driven build graph, cross-ABI CI, fuzzing, snapshots, and benchmarks.
- Guest shell initialization, fontconfig fragment, and terminfo source.

### Fixed
- Pointer-width-safe `process_vm_readv` / `PTRACE_PEEKDATA` reads on 32-bit ABIs.
- Child exit codes now match the guest process for integration tests.
