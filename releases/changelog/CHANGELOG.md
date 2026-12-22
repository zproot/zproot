# Changelog

All notable changes to zproot. Format follows Keep a Changelog; versions use
semantic versioning.

## [Unreleased]

## [0.1.0]

### Added

- ptrace syscall loop with argument reading
- Path rewriting for `openat`, `openat2`, `statx`, `newfstatat`, `readlinkat`
  and `faccessat`
- Rootfs prefix with passthrough roots and clamped `..`
- `SIGSYS` handler that returns `-ENOSYS`
- Android (`aarch64-linux-android`) and musl builds
- `PT_INTERP` loader for dynamically linked guest binaries
