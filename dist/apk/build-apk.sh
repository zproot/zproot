#!/usr/bin/env bash
# Package the native libraries and guest assets into an unsigned APK.
# Requires Android SDK build-tools (aapt2, zipalign) on PATH.
set -euo pipefail
# shellcheck source=../../build/scripts/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../../build/scripts/common.sh"

cd "$ZPROOT_ROOT"

for tool in aapt2 zipalign; do
    command -v "$tool" >/dev/null 2>&1 || die "missing $tool (install Android SDK build-tools)"
done

bash dist/android/package.sh
bash dist/musl/package.sh

stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT
mkdir -p "$stage/lib" "$stage/assets"
cp -R dist/android/jniLibs/. "$stage/lib/"
cp -R assets/. "$stage/assets/"

apk="$ZPROOT_ROOT/dist/apk/zproot-unsigned.apk"
run aapt2 link \
    -o "$apk" \
    -I "${ANDROID_JAR:?set ANDROID_JAR to android.jar}" \
    --manifest dist/apk/AndroidManifest.xml \
    --min-sdk-version 24 \
    --target-sdk-version 35 \
    -A "$stage/assets" \
    "$stage"/lib/*/*.so

run zipalign -f -p 4 "$apk" "$apk.aligned"
mv "$apk.aligned" "$apk"
info "unsigned APK: $apk (sign with apksigner before distribution)"
