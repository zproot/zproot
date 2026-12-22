# Recap: Android ABI support and repository cleanup

Date: 2026-12-22

## Summary

This change adds support for all four Android ABIs and fills every empty
folder in the repository with real content.

## Supported Android ABIs

| ABI | Zig target | Status |
|-----|------------|--------|
| `arm64-v8a` | `aarch64-linux-android` | supported, primary target |
| `armeabi-v7a` | `arm-linux-androideabi` | supported, 32-bit ARM |
| `x86_64` | `x86_64-linux-android` | supported |
| `x86` | `x86-linux-android` | supported, 32-bit x86 |

### Tracer and loader changes

- Register read/write for aarch64, arm, x86_64 and x86 (`src/regs/regs.zig`,
  `src/common/types.zig`).
- `clone` based fork for ARM and x86 (`src/exec/fork.zig`).
- Per-architecture path syscall numbers (`src/syscall/numbers.zig`).
- `SIGSYS` skip and syscall number offset on 32-bit
  (`src/seccomp/sigsys.zig`).
- ELF32 and ELF64 `PT_INTERP` locate and patch (`src/exec/interp.zig`).
- 32-bit loader path: ELF32 headers, `mmap2`, ARM and x86 entry and transfer
  (`src/loader/main.zig`, `src/loader/layout.zig`).
- Address-size casts for 32-bit memory access (`src/memory/*.zig`).

## Repository folders

All `.gitkeep` placeholders are removed. The folders now hold:

- **GitHub**: issue templates, pull request template, security policy,
  funding, dependabot, org profile, composite build-check action, valid
  `.github/CODEOWNERS`.
- **Scripts**: build (Android ABI selection, `all`, `host`), CI check, dev
  env, format, install (device over `adb`, ABI aware), lint, release
  packaging, test.
- **Examples**: static C programs for hello, `execve`, path rewrite and
  `SIGSYS`, plus a rootfs demo script.
- **Tools**: ELF inspector, binary inspector, disassembly wrapper, GDB
  register helper and notes for planned tools.
- **Configs, CI, docs, tests, assets, releases, patches and third-party**:
  target matrix, editor config, pre-commit and prepare-commit-msg hooks,
  architecture and Android docs, integration and e2e scripts, release
  templates and notices.

## CI and release

- `.github/workflows/build.yml` runs unit tests, format check and a build
  matrix over the four Android ABIs, plus an `aarch64-linux-musl` job.
- `scripts/release/package.sh` builds five tarballs: four Android ABIs and
  musl, with `SHA256SUMS`.

## Checks run

- `zig build test`: 13 of 13 tests passed.
- `bash scripts/build/build.sh all`: all four ABIs build (`zproot` and
  `zproot-loader`); `file` shows the expected ELF class and machine.
- `zig build -Dtarget=aarch64-linux-musl -Doptimize=ReleaseSafe`: exit 0.
- Host build, `test/integration/run.sh` (`integration: ok`),
  `scripts/lint/lint.sh`, `scripts/format/format.sh`,
  `scripts/release/package.sh 0.1.0`: exit 0.
- `bash -n` on all shell scripts, `py_compile` on both Python tools, JSON
  check on `build/ci/matrix.json`.

## Known limits

- 32-bit ARM and x86 code paths compile but were not run on a device or
  emulator. Verify them on hardware before release.
- The tracer cannot rewrite the first `execve`; pass the host path of the
  program for the first argument.
- YAML files were not parsed in the check environment (no YAML parser
  installed).
- Device install and e2e scripts were not run here (no `adb` or device).

## Commit trailer

Commits made with the repository hooks credit
`codebuff-team <230265278+codebuff-team@users.noreply.github.com>`.
