# Contributing

1. Read `docs/clean-room/clean-room.md` first. Clean-room provenance is a hard
   requirement for MIT compatibility.
2. Install Zig 0.16.0 and Python 3.
3. Before opening a PR, run:

```bash
zig build test
bash scripts/ci/check.sh
bash test/integration/run.sh
python3 test/fuzz/fuzz_paths.py
python3 test/snapshots/check.py
bash scripts/lint/lint.sh
```

4. Add unit tests in `test/unit/` for new logic, and update
   `test/snapshots/path_cases.txt` (then regenerate `path_expected.txt` with
   `python3 test/snapshots/check.py`) when path translation behavior changes.
5. Update `build/ci/matrix.json` only when adding a genuinely supported target;
   `build.zig` generates `build-<name>` steps from that file.
6. Record architecture decisions in `docs/adr/`.

Format Zig sources with `zig fmt` (`bash scripts/format/format.sh`) and keep
shell scripts compatible with `bash -n` and shellcheck.
