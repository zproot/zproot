# zproot

Linux on Android and iOS, without root, jailbreak, or Termux.

zproot is a clean-room Zig reimplementation of the PRoot concept. A ptrace
based tracer rewrites syscall paths so a Linux distribution runs inside the
app sandbox with no special privileges.

## Repositories

| Repository | Description |
|------------|-------------|
| [zproot](https://github.com/zproot/zproot) | ptrace tracer core and PT_INTERP loader, written in Zig |
| [zproot-android](https://github.com/zproot/zproot-android) | Android app that runs Linux distributions on any device, no root |
| [zyx](https://github.com/zproot/zyx) | Minimal static shell and coreutils for zproot guests |

## License

All repositories use the MIT license.
