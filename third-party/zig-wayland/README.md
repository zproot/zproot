# Zig Wayland wire protocol

`wayland.zig` implements request/event header encoding and the stable core
protocol opcodes from the public Wayland specification. It is a clean-room
module for a future graphical frontend and is not part of the tracer.

```bash
zig test third-party/zig-wayland/wayland.zig
```
