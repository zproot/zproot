# ADR 0001: Zig and clean-room rewrite

- Status: accepted
- Date: 2026-09-12

## Context

PRoot and its forks are GPL-licensed C projects. zproot must ship inside a
closed and MIT-licensed app and must cross-compile to Android without an
NDK C toolchain.

## Decision

Write the tracer, path translator and loader from scratch in Zig 0.16.0.
Use only the Linux man pages, syscall tables, the ELF specification and the
PRoot paper. Do not read GPL sources. See `docs/clean-room/clean-room.md`.

## Consequences

- The project is MIT licensed and owns its copyright.
- `zig build -Dtarget=aarch64-linux-android` builds the tracer directly.
- All new code must follow the clean-room statement in the PR template.
