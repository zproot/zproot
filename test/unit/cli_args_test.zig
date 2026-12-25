const std = @import("std");
const args = @import("cli_args");

test "parse flags and program arguments" {
    const opts = try args.parse(&.{ "zproot", "--rootfs", "/data/rootfs", "--loader", "/lib/ld.so", "/bin/sh", "-c", "echo hi" });
    try std.testing.expectEqualStrings("/data/rootfs", opts.rootfs.?);
    try std.testing.expectEqualStrings("/lib/ld.so", opts.loader.?);
    try std.testing.expect(opts.patched == null);
    try std.testing.expectEqualStrings("/bin/sh", opts.program);
    try std.testing.expectEqual(@as(usize, 3), opts.program_args.len);
    try std.testing.expectEqualStrings("-c", opts.program_args[1]);
}

test "parse --patched and reject missing values" {
    const opts = try args.parse(&.{ "zproot", "--patched", "/tmp/patched", "/bin/true" });
    try std.testing.expectEqualStrings("/tmp/patched", opts.patched.?);
    try std.testing.expectError(error.MissingValue, args.parse(&.{ "zproot", "--rootfs" }));
    try std.testing.expectError(error.MissingValue, args.parse(&.{ "zproot", "--loader" }));
    try std.testing.expectError(error.MissingValue, args.parse(&.{ "zproot", "--patched" }));
}

test "parse rejects unknown flags and missing program" {
    try std.testing.expectError(error.UnknownFlag, args.parse(&.{ "zproot", "--unknown", "/bin/true" }));
    try std.testing.expectError(error.MissingProgram, args.parse(&.{"zproot"}));
    try std.testing.expectError(error.MissingProgram, args.parse(&.{ "zproot", "--rootfs", "/r" }));
}
