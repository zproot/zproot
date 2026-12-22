# Terminfo

Compiled terminfo entries are not stored here. `assets/shell-init/env.sh`
sets `TERM=xterm-256color` and the guest distribution provides the matching
entry through its `ncurses-base` or `ncurses-terminfo-base` package.

If a custom entry is needed, put the source entry in this folder and compile
it during rootfs setup with `tic -x -o /usr/share/terminfo <entry>`.
