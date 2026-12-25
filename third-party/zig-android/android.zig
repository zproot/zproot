//! Minimal clean-room Android NDK constants and ABI mapping used by the
//! zproot packaging layer. Not linked into the tracer or loader.
const std = @import("std");

pub const Abi = enum {
    arm64_v8a,
    armeabi_v7a,
    x86_64,
    x86,

    pub fn gradleName(self: Abi) []const u8 {
        return switch (self) {
            .arm64_v8a => "arm64-v8a",
            .armeabi_v7a => "armeabi-v7a",
            .x86_64 => "x86_64",
            .x86 => "x86",
        };
    }

    pub fn zigTriple(self: Abi) []const u8 {
        return switch (self) {
            .arm64_v8a => "aarch64-linux-android",
            .armeabi_v7a => "arm-linux-android",
            .x86_64 => "x86_64-linux-android",
            .x86 => "x86-linux-android",
        };
    }

    pub fn is64Bit(self: Abi) bool {
        return self == .arm64_v8a or self == .x86_64;
    }

    pub fn fromZigTriple(triple: []const u8) ?Abi {
        for (std.enums.values(Abi)) |abi| {
            if (std.mem.eql(u8, abi.zigTriple(), triple)) return abi;
        }
        return null;
    }
};

pub const AAPI_LEVEL_MIN_SUPPORTED: u32 = 24; // Android 7.0 (Nougat)
pub const AAPI_LEVEL_TARGET: u32 = 35; // Android 15
pub const AWINDOW_FLAG_FULLSCREEN: u32 = 0x00000400;
pub const AINPUT_EVENT_TYPE_KEY: i32 = 1;
pub const AINPUT_EVENT_TYPE_MOTION: i32 = 2;
pub const ALOOPER_EVENT_INPUT: i32 = 1;
pub const ALOOPER_EVENT_OUTPUT: i32 = 2;
pub const ALOOPER_EVENT_ERROR: i32 = 3;
pub const ALOOPER_EVENT_HANGUP: i32 = 4;

/// Extern layout matching ANativeWindow_Base from the public NDK header.
pub const ANativeWindow_Base = extern struct {
    width: i32,
    height: i32,
    strides: i32,
    format: i32,
};

test "ABI mapping round-trips all four Android targets" {
    for (std.enums.values(Abi)) |abi| {
        try std.testing.expectEqual(abi, Abi.fromZigTriple(abi.zigTriple()).?);
        try std.testing.expect(abi.gradleName().len > 0);
    }
    try std.testing.expect(Abi.arm64_v8a.is64Bit());
    try std.testing.expect(!Abi.armeabi_v7a.is64Bit());
    try std.testing.expect(Abi.fromZigTriple("x86_64-linux-musl") == null);
}
