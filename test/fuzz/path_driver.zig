const std = @import("std");
const path = @import("path_prefix");

/// Reads guest paths (one per line) from stdin and prints the translated
/// host path, or REJECT for inputs that cannot be translated.
pub fn main(init: std.process.Init) !void {
    if (!path.setRootfs("/data/rootfs")) return error.RootfsSetupFailed;

    const io = init.io;
    const stdin = std.Io.File.stdin();
    const stdout = std.Io.File.stdout();
    var buf: [8192]u8 = undefined;
    var pending: [4096]u8 = undefined;
    var pending_len: usize = 0;
    var line_out: [8192]u8 = undefined;
    var translated_buf: [8192]u8 = undefined;

    while (true) {
        const n = stdin.readStreaming(io, &.{&buf}) catch |err| switch (err) {
            error.EndOfStream => break,
            else => return err,
        };
        if (n == 0) break;
        for (buf[0..n]) |ch| {
            if (ch == '\n') {
                const text = try emit(&line_out, &translated_buf, pending[0..pending_len]);
                try stdout.writeStreamingAll(io, text);
                pending_len = 0;
            } else if (ch != '\r' and pending_len < pending.len) {
                pending[pending_len] = ch;
                pending_len += 1;
            }
        }
    }
    if (pending_len > 0) {
        const text = try emit(&line_out, &translated_buf, pending[0..pending_len]);
        try stdout.writeStreamingAll(io, text);
    }
}

fn emit(out: []u8, translated_buf: []u8, line: []const u8) ![]const u8 {
    if (path.build(translated_buf, line)) |result| {
        return std.fmt.bufPrint(out, "{s} => {s}\n", .{ line, result });
    } else {
        return std.fmt.bufPrint(out, "{s} => REJECT\n", .{line});
    }
}
