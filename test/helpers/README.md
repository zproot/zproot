# Test helpers

Shared shell helpers for tests belong here. Planned helpers:

- `build-fixture.sh`: compile a static test binary from `examples/`
- `make-rootfs.sh`: create a temporary rootfs with `/bin` and `/etc`

Keep helpers POSIX shell or bash and free of external dependencies beyond
`zig` and standard coreutils.
