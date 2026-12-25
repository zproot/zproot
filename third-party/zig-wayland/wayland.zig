//! Minimal clean-room Wayland core wire-protocol definitions for the public
//! stable protocol (wayland.xml). Used by a future app shell; not linked into
//! the tracer or loader.
const std = @import("std");

pub const WL_DISPLAY_ID: u32 = 1;
pub const WL_REGISTRY_ID: u32 = 2;

pub const DisplayOpcode = enum(u16) {
    sync = 0,
    get_registry = 1,
};

pub const RegistryOpcode = enum(u16) {
    bind = 0,
};

pub const RegistryEvent = enum(u16) {
    global = 0,
    global_remove = 1,
};

pub const WlSurfaceOpcode = enum(u16) {
    destroy = 0,
    attach = 1,
    damage = 2,
    frame = 3,
    set_opaque_region = 4,
    set_input_region = 5,
    commit = 6,
    set_buffer_transform = 7,
    set_buffer_scale = 8,
    damage_buffer = 9,
};

pub const WlShmOpcode = enum(u16) {
    release = 0,
    create_pool = 1,
};

pub const WlShmPoolOpcode = enum(u16) {
    destroy = 0,
    create_buffer = 1,
    set_pool_size = 2,
};

pub const WlBufferOpcode = enum(u16) {
    destroy = 0,
};

pub const WlCompositorOpcode = enum(u16) {
    destroy = 0,
    create_surface = 1,
    create_region = 2,
};

pub const WlShmFormat = enum(u32) {
    argb8888 = 0,
    xrgb8888 = 1,
};

/// Serialize a Wayland request header: object id (u32), opcode+size (u32).
pub fn writeHeader(out: []u8, object_id: u32, opcode: u16, body_len: u32) !usize {
    if (out.len < 8) return error.BufferTooSmall;
    const total_len: u32 = 8 + body_len;
    if (total_len > std.math.maxInt(u16)) return error.MessageTooLarge;
    std.mem.writeInt(u32, out[0..4], object_id, .little);
    std.mem.writeInt(u32, out[4..8], (@as(u32, opcode) << 16) | total_len, .little);
    return total_len;
}

/// Parse a Wayland event header into its object id, opcode, and total length.
pub const Header = struct {
    object_id: u32,
    opcode: u16,
    length: u16,
};

pub fn readHeader(bytes: []const u8) !Header {
    if (bytes.len < 8) return error.TruncatedMessage;
    const object_id = std.mem.readInt(u32, bytes[0..4], .little);
    const word = std.mem.readInt(u32, bytes[4..8], .little);
    const length: u16 = @intCast(word & 0xffff);
    if (length < 8) return error.InvalidLength;
    return .{
        .object_id = object_id,
        .opcode = @intCast(word >> 16),
        .length = length,
    };
}

/// Write a `wl_display.sync` request with a callback id.
pub fn writeDisplaySync(out: []u8, callback_id: u32) !usize {
    const n = try writeHeader(out, WL_DISPLAY_ID, @intFromEnum(DisplayOpcode.sync), 4);
    std.mem.writeInt(u32, out[8..12], callback_id, .little);
    return n;
}

test "Wayland headers encode and decode" {
    var buf: [16]u8 = undefined;
    const n = try writeDisplaySync(&buf, 7);
    try std.testing.expectEqual(@as(usize, 12), n);
    const h = try readHeader(buf[0..n]);
    try std.testing.expectEqual(WL_DISPLAY_ID, h.object_id);
    try std.testing.expectEqual(@as(u16, 0), h.opcode);
    try std.testing.expectEqual(@as(u16, 12), h.length);
    try std.testing.expectEqual(@as(u32, 7), std.mem.readInt(u32, buf[8..12], .little));
}
