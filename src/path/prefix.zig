const std = @import("std");

const passthrough = [_][]const u8{
    "/proc", "/sys", "/dev", "/system", "/apex", "/vendor", "/linkerconfig",
};

pub var rootfs_buf: [512]u8 = undefined;
pub var rootfs_len: usize = 0;

pub fn rootfs() []const u8 {
    return rootfs_buf[0..rootfs_len];
}

/// Set an absolute, normalized rootfs path.
///
/// A trailing slash is removed (except for "/"). Dot components and repeated
/// separators are rejected so comparisons and path construction have one
/// unambiguous representation.
pub fn setRootfs(path: []const u8) bool {
    if (path.len == 0 or path[0] != '/') return false;
    if (std.mem.indexOfScalar(u8, path, 0) != null) return false;

    var len = path.len;
    while (len > 1 and path[len - 1] == '/') : (len -= 1) {}
    if (len > rootfs_buf.len) return false;
    if (len > 1) {
        var start: usize = 1;
        var i: usize = 1;
        while (i <= len) : (i += 1) {
            if (i == len or path[i] == '/') {
                const component = path[start..i];
                if (component.len == 0 or
                    std.mem.eql(u8, component, ".") or
                    std.mem.eql(u8, component, ".."))
                {
                    return false;
                }
                start = i + 1;
            }
        }
    }

    @memcpy(rootfs_buf[0..len], path[0..len]);
    rootfs_len = len;
    return true;
}

fn isUnderRootfs(path: []const u8) bool {
    if (rootfs_len == 0 or path.len == 0) return false;
    const root = rootfs();
    if (std.mem.eql(u8, path, root)) return true;
    if (std.mem.eql(u8, root, "/")) return path[0] == '/';
    return path.len > root.len and
        std.mem.startsWith(u8, path, root) and
        path[root.len] == '/';
}

fn containsParentComponent(path: []const u8) bool {
    var start: usize = 0;
    for (path, 0..) |ch, i| {
        if (ch == '/') {
            if (i - start == 2 and std.mem.eql(u8, path[start..i], "..")) return true;
            start = i + 1;
        }
    }
    return path.len - start == 2 and std.mem.eql(u8, path[start..], "..");
}

pub fn shouldPrefix(path: []const u8) bool {
    if (path.len == 0 or path[0] != '/') return false;
    // A literal path beneath rootfs is not necessarily a host-rootfs path if it
    // contains '..'; normalize it as a guest path rather than passing it through.
    if (containsParentComponent(path)) return true;
    for (passthrough) |p| {
        if (std.mem.startsWith(u8, path, p)) {
            if (path.len == p.len or path[p.len] == '/') return false;
        }
    }
    return !isUnderRootfs(path);
}

/// Build the host path corresponding to an absolute guest path. Repeated
/// separators and '.' are removed; in-root '..' components remain for the
/// kernel to resolve, while excess '..' components are clamped at rootfs.
/// The result excludes the trailing NUL byte.
pub fn build(new_buf: []u8, guest_path: []const u8) ?[]const u8 {
    if (rootfs_len == 0 or guest_path.len == 0 or guest_path[0] != '/') return null;
    if (std.mem.indexOfScalar(u8, guest_path, 0) != null) return null;
    const root = rootfs();
    if (root.len >= new_buf.len) return null;
    @memcpy(new_buf[0..root.len], root);
    var out_len = root.len;
    var depth: usize = 0;
    var i: usize = 1;
    while (i < guest_path.len) {
        while (i < guest_path.len and guest_path[i] == '/') : (i += 1) {}
        if (i == guest_path.len) break;
        const start = i;
        while (i < guest_path.len and guest_path[i] != '/') : (i += 1) {}
        const component = guest_path[start..i];
        if (std.mem.eql(u8, component, ".")) continue;
        if (std.mem.eql(u8, component, "..")) {
            if (depth > 0) {
                const need_separator = if (std.mem.eql(u8, root, "/")) out_len > 1 else true;
                const extra: usize = if (need_separator) 3 else 2;
                if (extra > new_buf.len - out_len - 1) return null;
                if (need_separator) {
                    new_buf[out_len] = '/';
                    out_len += 1;
                }
                @memcpy(new_buf[out_len .. out_len + 2], "..");
                out_len += 2;
                depth -= 1;
            }
            continue;
        }
        const need_separator = if (std.mem.eql(u8, root, "/")) out_len > 1 else true;
        const extra = component.len + @as(usize, if (need_separator) 1 else 0);
        if (extra > new_buf.len - out_len - 1) return null;
        if (need_separator) {
            new_buf[out_len] = '/';
            out_len += 1;
        }
        @memcpy(new_buf[out_len .. out_len + component.len], component);
        out_len += component.len;
        depth += 1;
    }
    const needs_directory = guest_path[guest_path.len - 1] == '/' or
        std.mem.endsWith(u8, guest_path, "/.") or
        std.mem.endsWith(u8, guest_path, "/..");
    if (needs_directory and new_buf[out_len - 1] != '/') {
        if (out_len + 1 >= new_buf.len) return null;
        new_buf[out_len] = '/';
        out_len += 1;
    }
    if (out_len >= new_buf.len) return null;
    new_buf[out_len] = 0;
    return new_buf[0..out_len];
}

test "normalizes rootfs trailing slash and rejects unsafe forms" {
    try std.testing.expect(setRootfs("/data/local/rootfs///"));
    try std.testing.expectEqualStrings("/data/local/rootfs", rootfs());
    try std.testing.expect(!setRootfs("relative/rootfs"));
    try std.testing.expect(!setRootfs("/data/../rootfs"));
    try std.testing.expect(!setRootfs("/data//rootfs"));
    try std.testing.expect(!setRootfs("/data/./rootfs"));
    try std.testing.expect(!setRootfs("/data/rootfs\x00tail"));
}

test "passthrough paths use component boundaries" {
    try std.testing.expect(setRootfs("/data/rootfs"));
    try std.testing.expect(!shouldPrefix("/proc/self/status"));
    try std.testing.expect(!shouldPrefix("/dev/null"));
    try std.testing.expect(shouldPrefix("/procx/file"));
    try std.testing.expect(shouldPrefix("/device/file"));
    try std.testing.expect(!shouldPrefix("relative/file"));
}

test "rootfs containment uses a component boundary" {
    try std.testing.expect(setRootfs("/data/rootfs/"));
    try std.testing.expect(!shouldPrefix("/data/rootfs/bin/sh"));
    try std.testing.expect(!shouldPrefix("/data/rootfs"));
    try std.testing.expect(shouldPrefix("/data/rootfs-old/bin/sh"));
    try std.testing.expect(shouldPrefix("/data/rootfs2"));
}

test "build normalizes paths and clamps traversal at rootfs" {
    var out: [128]u8 = undefined;
    try std.testing.expect(setRootfs("/data/rootfs"));
    const normalized = build(&out, "/a//./b/../c").?;
    try std.testing.expectEqualStrings("/data/rootfs/a/b/../c", normalized);
    const escaped = build(&out, "/../../etc").?;
    try std.testing.expectEqualStrings("/data/rootfs/etc", escaped);
    try std.testing.expectEqual(@as(u8, 0), out[escaped.len]);
    const nested_escape = build(&out, "/a/../../etc").?;
    try std.testing.expectEqualStrings("/data/rootfs/a/../etc", nested_escape);
    const trailing_slash = build(&out, "/file/").?;
    try std.testing.expectEqualStrings("/data/rootfs/file/", trailing_slash);
    const terminal_dot = build(&out, "/file/.").?;
    try std.testing.expectEqualStrings("/data/rootfs/file/", terminal_dot);
    try std.testing.expect(build(&out, "etc/os-release") == null);
    try std.testing.expect(setRootfs("/"));
    const root_result = build(&out, "/bin//./sh").?;
    try std.testing.expectEqualStrings("/bin/sh", root_result);
}

test "traversal cannot masquerade as an already-prefixed host path" {
    var out: [64]u8 = undefined;
    try std.testing.expect(setRootfs("/data/rootfs"));
    const guest = "/data/rootfs/../etc";
    try std.testing.expect(shouldPrefix(guest));
    const host = build(&out, guest).?;
    try std.testing.expectEqualStrings("/data/rootfs/data/rootfs/../etc", host);
}

test "build rejects output buffer overflow" {
    var out: [8]u8 = undefined;
    try std.testing.expect(setRootfs("/root"));
    try std.testing.expect(build(&out, "/etc/passwd") == null);
}
