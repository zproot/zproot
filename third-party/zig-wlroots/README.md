# Zig wlroots ABI bindings

`wlroots.zig` declares the extern ABI types and functions for the subset of
wlroots 0.18 needed by a minimal Wayland frontend. Linking requires a system
wlroots installation; the zproot tracer itself does not depend on it.

```bash
zig test third-party/zig-wlroots/wlroots.zig
```
