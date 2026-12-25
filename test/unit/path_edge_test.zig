const std = @import("std");
const path = @import("path_prefix");

test "rootfs '/' maps guest paths onto the host root" {
    try std.testing.expect(path.setRootfs("/"));
    var out: [64]u8 = undefined;
    try std.testing.expectEqualStrings("/etc/passwd", path.build(&out, "/etc/passwd").?);
    try std.testing.expectEqualStrings("/bin/sh", path.build(&out, "/../../bin//sh").?);
    try std.testing.expect(!path.shouldPrefix("/etc/passwd"));
    try std.testing.expect(!path.shouldPrefix("/proc/self/exe"));
}

test "repeated separators, dots, and long tails are handled" {
    try std.testing.expect(path.setRootfs("/data/rootfs"));
    var out: [32]u8 = undefined;
    try std.testing.expect(path.build(&out, "/a/very/long/path/that/overflows") == null);
    try std.testing.expectEqualStrings("/data/rootfs/a/b/c", path.build(&out, "/a/b/c").?);
    try std.testing.expectEqualStrings("/data/rootfs/a/b/c", path.build(&out, "///a/./b/c").?);
    try std.testing.expect(path.build(&out, "") == null);
    try std.testing.expect(path.build(&out, "relative") == null);
}
