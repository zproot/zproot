# Fuzzing targets

Good fuzz targets when a harness is added:

- `src/exec/interp.zig`: `locate` and `patch` on mutated ELF headers,
  program headers and truncated files
- `src/loader/layout.zig`: `loadBiasAlignment` and `alignUpTo` on arbitrary
  alignment values
- `src/path/prefix.zig`: `build` with mutated guest paths and small buffers

Until a harness exists, the unit tests cover the boundary cases.
