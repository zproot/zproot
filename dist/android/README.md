# Android artifacts

CI writes `zproot` and `zproot-loader` for `aarch64-linux-android` here.
The Android app copies these two files into its `nativeLibraryDir`.
Do not commit binaries. See `.github/workflows/build.yml`.
