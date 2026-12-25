# Release checklist

- [ ] `zig build test` passes on Linux
- [ ] `bash scripts/ci/check.sh` builds every matrix target
- [ ] `bash test/integration/run.sh`, `test/regression/run.sh`, `test/e2e/run.sh` pass
- [ ] `python3 test/fuzz/fuzz_paths.py` and `python3 test/snapshots/check.py` pass
- [ ] `bash scripts/lint/lint.sh` passes
- [ ] Update `releases/changelog/CHANGELOG.md` and copy notes to `releases/templates/release-notes.md`
- [ ] `VERSION=vX.Y.Z bash scripts/release/release.sh`
- [ ] `bash dist/checksums/generate.sh` and verify with `sha256sum -c`
- [ ] Build Android native libraries (`bash dist/android/package.sh`) and verify ELF classes with `readelf -h`
- [ ] Tag `vX.Y.Z` on `master` and publish artifacts
