# Linker scripts

zproot builds position-independent executables through `build.zig`
(`pie = true`, `link_libc = false`), so no custom linker script is needed.
If a fixed layout is required later (for example, a loader entry symbol at a
known address), put the script here and reference it from `build.zig` with
`exe.setLinkerScript(...)`.
