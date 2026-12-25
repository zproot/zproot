# Guest terminfo

`xterm-256color-zproot.ti` is an ncurses terminfo source for terminals provided
by Android terminal emulators. It avoids private modes that some emulators do
not implement while keeping 256-color SGR and standard cursor/key sequences.

Compile and install into a guest rootfs:

```bash
tic -x -o <rootfs>/usr/share/terminfo assets/terminfo/xterm-256color-zproot.ti
TERM=xterm-256color-zproot
```

Fallback to `xterm-256color` or `vt100` if `tic` is unavailable in the host.
