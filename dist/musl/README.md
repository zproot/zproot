# Static musl Linux bundles

`package.sh` builds fully static `zproot` and `zproot-loader` executables for
`aarch64-linux-musl` and `x86_64-linux-musl`, plus guest shell init assets,
and writes per-target tarballs into `dist/musl/`.

These bundles run on plain Linux hosts without glibc or Android, which makes
them convenient for integration testing and for bootstrapping a rootfs before
deploying to Android.

```bash
bash dist/musl/package.sh
sha256sum -c dist/checksums/SHA256SUMS
```
