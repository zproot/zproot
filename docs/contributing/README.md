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

5. Optional: install the git hooks that add the co-author trailer:
   `ln -s ../../configs/hooks/prepare-commit-msg .git/hooks/prepare-commit-msg`
   and `ln -s ../../configs/hooks/pre-commit .git/hooks/pre-commit`.
6. Add the clean-room statement to your pull request. Do not paste code from
   proot, termux-proot, proot-distro or oonid/pr, and do not cite their
   commits.

Bug reports go through the issue templates. Security problems go through the
Security tab, not the issue tracker.
