# Checksums

`SHA256SUMS` is generated from built artifacts with:

```bash
bash dist/checksums/generate.sh
```

Verify on Linux with:

```bash
cd <repo-root> && sha256sum -c dist/checksums/SHA256SUMS
```

The file is intentionally empty in source checkouts; CI and release scripts
populate it when producing tarballs and Android native libraries.
