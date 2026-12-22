# Deploy

zproot has no server or store deployment. Distribution happens in two ways:

1. The Android app in `zproot/zproot-android` packages `zproot` and
   `zproot-loader` into the APK.
2. GitHub Releases on this repository carry the tarballs built by
   `scripts/release/package.sh`.

Do not add push or publish credentials to scripts here.
