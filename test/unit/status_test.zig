const std = @import("std");
const status = @import("status");

test "wait status decodes exited and signal-stopped states" {
    const exited_ok: u32 = 0 << 8;
    try std.testing.expect(status.WIFEXITED(exited_ok));
    try std.testing.expect(!status.WIFSTOPPED(exited_ok));
    try std.testing.expectEqual(@as(u8, 0), status.WEXITSTATUS(exited_ok));

    const exited_42: u32 = 42 << 8;
    try std.testing.expect(status.WIFEXITED(exited_42));
    try std.testing.expectEqual(@as(u8, 42), status.WEXITSTATUS(exited_42));

    const stopped_sigtrap: u32 = (5 << 8) | 0x7f;
    try std.testing.expect(status.WIFSTOPPED(stopped_sigtrap));
    try std.testing.expect(!status.WIFEXITED(stopped_sigtrap));
    try std.testing.expectEqual(@as(i32, 5), status.WSTOPSIG(stopped_sigtrap));

    const stopped_sigsys: u32 = (31 << 8) | 0x7f;
    try std.testing.expect(status.WIFSTOPPED(stopped_sigsys));
    try std.testing.expectEqual(@as(i32, 31), status.WSTOPSIG(stopped_sigsys));
}
