# Test scripts

Run `bash scripts/test/test.sh` for unit tests plus the host smoke test.
Individual suites live in `test/`:

- `test/unit`: notes on unit tests compiled from `src/`
- `test/integration/run.sh`: host smoke test with a rootfs prefix
- `test/e2e/run.sh`: device or emulator check (skips when not available)
