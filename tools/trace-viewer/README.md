# trace-viewer

The tracer logs one `syscall nr=<n>` line and one `path=<string>` line per
traced path syscall. The numbers are the raw architecture syscall numbers
from `src/syscall/numbers.zig`.

A viewer is planned that reads those lines and prints syscall names and
rewritten paths side by side. For now use:

```bash
zig-out/bin/zproot --rootfs /path/rootfs /bin/sh 2>&1 | grep -E 'syscall nr=|path=|execve:'
```
