# ADR 0001: Clean-room Zig implementation

- Status: accepted
- Date: 2025-01

## Context

The upstream PRoot implementation is GPL-2.0. Bundling it in an MIT-licensed
Android app would force GPL distribution of the combined work. Zig 0.16.0
provides cross-compilation for all four Android ABIs and direct Linux syscall
access without libc.

## Decision

Write the tracer, loader, path translator, and tooling from scratch in Zig under
the MIT license. Consult only public man pages, the PRoot academic paper,
public CLI documentation, and Linux kernel syscall tables. Never read or copy
source from proot, termux-proot, proot-distro, or oonid/pr.

See `docs/clean-room/clean-room.md` for the full policy.

## Consequences

- Full copyright ownership and MIT compatibility.
- We must maintain our own ABI tables and ptrace/stage-2 loader logic.
- Contributors must attest to clean-room provenance in PRs.
