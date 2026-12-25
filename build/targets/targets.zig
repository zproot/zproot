const std = @import("std");

/// One entry of build/ci/matrix.json.
pub const BuildEntry = struct {
    name: []const u8,
    target: []const u8,
    optimize: []const u8,
    artifacts: []const []const u8,
};

pub const Matrix = struct {
    version: u32,
    zig_version: []const u8,
    builds: []const BuildEntry,
};

pub const default_matrix_path = "build/ci/matrix.json";

/// Load and validate the checked-in CI build matrix.
/// The caller owns the returned parsed value.
pub fn load(io: std.Io, allocator: std.mem.Allocator) !std.json.Parsed(Matrix) {
    const matrix_json = try std.Io.Dir.cwd().readFileAlloc(io, default_matrix_path, allocator, .limited(1024 * 1024));
    defer allocator.free(matrix_json);
    const parsed = try std.json.parseFromSlice(Matrix, allocator, matrix_json, .{
        .allocate = .alloc_always,
        .ignore_unknown_fields = true,
    });
    if (parsed.value.version != 1) return error.UnsupportedMatrixVersion;
    if (parsed.value.builds.len == 0) return error.EmptyMatrix;
    for (parsed.value.builds) |entry| {
        if (entry.name.len == 0 or entry.target.len == 0 or entry.artifacts.len == 0)
            return error.InvalidMatrixEntry;
        _ = try optimizeFromName(entry.optimize);
    }
    return parsed;
}

pub fn find(entries: []const BuildEntry, name: []const u8) ?BuildEntry {
    for (entries) |entry| {
        if (std.mem.eql(u8, entry.name, name)) return entry;
    }
    return null;
}

pub fn optimizeFromName(name: []const u8) !std.builtin.OptimizeMode {
    if (std.mem.eql(u8, name, "Debug")) return .Debug;
    if (std.mem.eql(u8, name, "ReleaseSafe")) return .ReleaseSafe;
    if (std.mem.eql(u8, name, "ReleaseFast")) return .ReleaseFast;
    if (std.mem.eql(u8, name, "ReleaseSmall")) return .ReleaseSmall;
    return error.UnknownOptimizeMode;
}

test "matrix loads and contains expected targets" {
    const parsed = try load(std.testing.io, std.testing.allocator);
    defer parsed.deinit();
    try std.testing.expectEqual(@as(u32, 1), parsed.value.version);
    try std.testing.expect(find(parsed.value.builds, "android-aarch64") != null);
    try std.testing.expect(find(parsed.value.builds, "musl-aarch64") != null);
    try std.testing.expect(find(parsed.value.builds, "missing") == null);
}

test "optimize name mapping" {
    try std.testing.expectEqual(std.builtin.OptimizeMode.Debug, try optimizeFromName("Debug"));
    try std.testing.expectEqual(std.builtin.OptimizeMode.ReleaseSafe, try optimizeFromName("ReleaseSafe"));
    try std.testing.expectEqual(std.builtin.OptimizeMode.ReleaseFast, try optimizeFromName("ReleaseFast"));
    try std.testing.expectEqual(std.builtin.OptimizeMode.ReleaseSmall, try optimizeFromName("ReleaseSmall"));
    try std.testing.expectError(error.UnknownOptimizeMode, optimizeFromName("O9"));
}
