const std = @import("std");
const builtin = @import("builtin");
const syscalls = @import("syscall_numbers");

test "path syscalls map to the correct argument indices" {
    try std.testing.expect(syscalls.isPath(syscalls.SYS_OPENAT));
    try std.testing.expect(syscalls.isPath(syscalls.SYS_OPENAT2));
    try std.testing.expect(syscalls.isPath(syscalls.SYS_STATX));
    try std.testing.expect(syscalls.isPath(syscalls.SYS_NEWFSTATAT));
    try std.testing.expect(syscalls.isPath(syscalls.SYS_READLINKAT));
    try std.testing.expect(syscalls.isPath(syscalls.SYS_FACCESSAT));
    try std.testing.expect(syscalls.isPath(syscalls.SYS_EXECVE));
    try std.testing.expect(syscalls.isPath(syscalls.SYS_EXECVEAT));
    try std.testing.expect(!syscalls.isPath(syscalls.SYS_EXECVE + 1000));

    try std.testing.expectEqual(@as(u8, 0), syscalls.pathArgIndex(syscalls.SYS_EXECVE));
    try std.testing.expectEqual(@as(u8, 1), syscalls.pathArgIndex(syscalls.SYS_OPENAT));
    try std.testing.expectEqual(@as(u8, 1), syscalls.pathArgIndex(syscalls.SYS_EXECVEAT));

    try std.testing.expect(syscalls.isExec(syscalls.SYS_EXECVE));
    try std.testing.expect(syscalls.isExec(syscalls.SYS_EXECVEAT));
    try std.testing.expect(!syscalls.isExec(syscalls.SYS_OPENAT));

    try std.testing.expectEqual(@as(u8, 2), syscalls.envpArgIndex(syscalls.SYS_EXECVE));
    try std.testing.expectEqual(@as(u8, 3), syscalls.envpArgIndex(syscalls.SYS_EXECVEAT));
}

test "syscall numbers match the compiled architecture" {
    if (builtin.cpu.arch == .x86_64) {
        try std.testing.expectEqual(@as(u64, 257), syscalls.SYS_OPENAT);
        try std.testing.expectEqual(@as(u64, 59), syscalls.SYS_EXECVE);
    } else if (builtin.cpu.arch == .aarch64) {
        try std.testing.expectEqual(@as(u64, 56), syscalls.SYS_OPENAT);
        try std.testing.expectEqual(@as(u64, 221), syscalls.SYS_EXECVE);
    }
}
