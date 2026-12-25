# Android APK packaging

`AndroidManifest.xml` declares the minimum SDK (24), target SDK (35), and
`extractNativeLibs="true"` so the four ABI native libraries are extracted with
executable permissions into `nativeLibraryDir`.

`build-apk.sh` requires Android SDK build-tools (`aapt2`, `zipalign`) and
`ANDROID_JAR` pointing at the platform's `android.jar`:

```bash
ANDROID_JAR="$ANDROID_HOME/platforms/android-35/android.jar" bash dist/apk/build-apk.sh
```

The output is an unsigned APK. Sign it with `apksigner` before installing:

```bash
apksigner sign --ks release.jks --out zproot.apk dist/apk/zproot-unsigned.apk
```

The tracer core itself is MIT-licensed Zig; no Java/Kotlin wrapper source is
required to build the native libraries.
