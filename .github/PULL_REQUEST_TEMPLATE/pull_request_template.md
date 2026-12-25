## Summary

Describe what changed and which Linux ABI(s) it affects.

## Verification

- [ ] `zig build test`
- [ ] `bash scripts/ci/check.sh` (all matrix targets)
- [ ] `bash test/integration/run.sh` on Linux
- [ ] `python3 test/fuzz/fuzz_paths.py`
- [ ] `python3 test/snapshots/check.py`

## Clean-room checklist

- [ ] No source from proot, termux-proot, proot-distro, or oonid/pr was read or copied
- [ ] No GPL-licensed code was incorporated
- [ ] New files are MIT-compatible
