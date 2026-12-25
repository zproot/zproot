const std = @import("std");
const path = @import("path_prefix");

const cases = [_][]const u8{
    "/etc/passwd",
    "/usr/lib/aarch64-linux-musl/libc.so",
    "/a//./b/../c/d/e/f",
    "/../../../../etc/os-release",
};

pub fn main(init: std.process.Init) !void {
    if (!path.setRootfs("/data/local/tmp/zproot-rootfs")) return error.RootfsSetupFailed;
    const iterations: u64 = 200_000;
    var out: [1024]u8 = undefined;
    var checksum: usize = 0;

    const start = std.Io.Timestamp.now(init.io, .awake);
    var i: u64 = 0;
    while (i < iterations) : (i += 1) {
        const p = cases[@intCast(i % cases.len)];
        if (path.build(&out, p)) |result| {
            checksum += result.len;
        }
    }
    const elapsed_ns: u64 = @intCast(start.durationTo(std.Io.Timestamp.now(init.io, .awake)).nanoseconds);
    const per_op: f64 = @as(f64, @floatFromInt(elapsed_ns)) / @as(f64, @floatFromInt(iterations));

    var line: [256]u8 = undefined;
    const text = try std.fmt.bufPrint(&line, "path.build: {d} iterations, {d:.1} ns/op (checksum={d})\n", .{
        iterations,
        per_op,
        checksum,
    });
    try std.Io.File.stdout().writeStreamingAll(init.io, text);
}
