# Release tarballs

`scripts/release/release.sh` produces one tarball per target in
`build/ci/matrix.json`:

```
zproot-<version>-<target>.tar.gz
  ├── zproot
  └── zproot-loader
```

SHA-256 digests are appended to `dist/checksums/SHA256SUMS` during the build.
Artifacts are generated on demand and are not checked into source control; this
directory is kept in the tree so release tooling has a stable output location.
