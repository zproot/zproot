# Android native library layout

`package.sh` cross-compiles all four Android ABIs from `build/ci/matrix.json`
and produces Gradle's `jniLibs` layout:

```
dist/android/jniLibs/
  arm64-v8a/   libzproot.so  libzproot_loader.so
  armeabi-v7a/ libzproot.so  libzproot_loader.so
  x86_64/      libzproot.so  libzproot_loader.so
  x86/         libzproot.so  libzproot_loader.so
```

Native libraries are placed in `nativeLibraryDir` so Android's W^X policy
permits mapping `libzproot_loader.so` as the `PT_INTERP` of dynamic guest
binaries. `libzproot.so` is a PIE executable invoked from the app's JNI layer.

Run the script on Linux with Zig 0.16.0 on `PATH`:

```bash
bash dist/android/package.sh
```
