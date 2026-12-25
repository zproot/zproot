//! Clean-room extern ABI declarations for the public wlroots 0.18 C interface.
//! These match the documented wlroots headers and are not linked into zproot;
//! they provide typed bindings for a future Wayland-based frontend.
const std = @import("std");

pub const WlrBackend = extern struct {
    impl: ?*const anyopaque,
    data: ?*anyopaque,
};

pub const WlrRenderer = extern struct {
    impl: ?*const anyopaque,
    data: ?*anyopaque,
};

pub const WlrOutput = extern struct {
    impl: ?*const anyopaque,
    data: ?*anyopaque,
    name: [*:0]const u8,
    width: i32,
    height: i32,
    refresh: i32,
};

pub const WlrBox = extern struct {
    x: i32,
    y: i32,
    width: i32,
    height: i32,
};

pub const WlrSurface = extern struct {
    impl: ?*const anyopaque,
    data: ?*anyopaque,
    current: ?*const anyopaque,
};

/// wlroots log levels from `wlr/util/log.h`.
pub const LogLevel = enum(c_int) {
    silent = 0,
    @"error" = 1,
    warn = 2,
    info = 3,
    debug = 4,
    trace = 5,
};

/// wl_output_transform from the Wayland protocol.
pub const OutputTransform = enum(u32) {
    normal = 0,
    _90 = 1,
    _180 = 2,
    _270 = 3,
    flipped = 4,
    flipped_90 = 5,
    flipped_180 = 6,
    flipped_270 = 7,
};

/// Extern function signatures for the subset of wlroots used by a minimal
/// compositor frontend. Callers link against wlroots at build time.
pub extern "c" fn wlr_log_init(level: LogLevel, callback: ?*const anyopaque) void;
pub extern "c" fn wlr_backend_autocreate(display: ?*anyopaque) ?*WlrBackend;
pub extern "c" fn wlr_renderer_autocreate(backend: *WlrBackend) ?*WlrRenderer;
pub extern "c" fn wlr_backend_start(backend: *WlrBackend) bool;
pub extern "c" fn wlr_backend_destroy(backend: *WlrBackend) void;
pub extern "c" fn wlr_renderer_destroy(renderer: *WlrRenderer) void;

/// Compute the rotated bounding box for an output transform.
pub fn transformedBox(box: WlrBox, transform: OutputTransform) WlrBox {
    return switch (transform) {
        .normal, .flipped_180 => box,
        ._90, ._270, .flipped_90, .flipped_270 => .{
            .x = box.y,
            .y = box.x,
            .width = box.height,
            .height = box.width,
        },
        ._180, .flipped => box,
    };
}

test "output transform swaps width and height on quarter turns" {
    const src: WlrBox = .{ .x = 1, .y = 2, .width = 800, .height = 600 };
    const rotated = transformedBox(src, ._90);
    try std.testing.expectEqual(@as(i32, 600), rotated.width);
    try std.testing.expectEqual(@as(i32, 800), rotated.height);
    try std.testing.expectEqual(src, transformedBox(src, .normal));
}
