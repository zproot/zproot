# Zig Android interface constants

`android.zig` maps Gradle Android ABIs to Zig target triples and defines the
NDK constants needed by the packaging/app layer. It has no external
dependencies and can be tested standalone with:

```bash
zig test third-party/zig-android/android.zig
```
