# Patch archive

This directory holds clean-room unified diffs authored for this repository and
its supported toolchains. All patches follow `patch -p1` / `git apply` layout
(`a/` and `b/` prefixes) and are stored as LF text.

| Subdirectory | Contents |
|--------------|----------|
| `custom/` | Optional opt-in patches for specific Android device partitions |
| `upstream/` | Patches applied to external toolchains or headers, if required |
| `archived/` | Historical diffs already applied on `master`, kept as design records |

Apply opt-in patches from the repository root:

```bash
bash patches/apply.sh --dry-run custom
bash patches/apply.sh custom
```

Revert them with `bash patches/apply.sh --reverse custom`.

## Policies

- No patch may contain code from proot, termux-proot, proot-distro, or oonid/pr
  (`docs/clean-room/clean-room.md`).
- Patches must state the Zig/toolchain version they were generated against.
- Prefer fixing `src/` directly over carrying long-lived downstream patches.
