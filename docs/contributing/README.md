# Contributing

1. Read `docs/clean-room/clean-room.md` first.
2. Use Zig 0.16.0.
3. Keep the tracer free of libc (`link_libc = false` in `build.zig`).
4. Run the checks:

```bash
zig fmt --check src build.zig
zig build test
zig build
```

5. Add the clean-room statement to your pull request. Do not paste code from
   proot, termux-proot, proot-distro or oonid/pr, and do not cite their
   commits.

Bug reports go through the issue templates. Security problems go through the
Security tab, not the issue tracker.
