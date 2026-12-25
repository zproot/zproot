# Optional custom patches

`0001-android-extra-passthrough.patch` adds `/odm`, `/product`, and
`/system_ext` to the passthrough roots in `src/path/prefix.zig` and
`src/compat/android.zig`. Apply it only when targeting Android 10+ devices
whose Bionic linker loads libraries from those dynamic partitions; otherwise
the default Android root set is sufficient.

```bash
bash patches/apply.sh --dry-run custom
bash patches/apply.sh custom
zig build test
```
