# Upstream toolchain patches

Zig 0.16.0 provides Linux sysroots for all four Android ABIs and musl targets
used by zproot, so no patches to the Zig toolchain or Linux headers are needed
at this time.

If a future Zig release changes syscall enum names or Android sysroot layouts,
place the corresponding `NNNN-description.patch` here with a header comment in
`patches/README.md` recording the Zig version and the reason for the patch.
Apply with `bash patches/apply.sh upstream`.
