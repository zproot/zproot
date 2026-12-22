# Zig toolchain

zproot needs **Zig 0.16.0**. The same version is pinned in
`.github/workflows/build.yml` and `build/ci/matrix.json`.

Check your local version:

```bash
zig version   # must print 0.16.0
```

The build uses `std.process.Init` and `std.os.linux`, so older Zig releases
will not compile the project.
