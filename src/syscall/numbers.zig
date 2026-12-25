const builtin = @import("builtin");
const arch = builtin.cpu.arch;

/// Linux syscall numbers for the supported ABIs.
pub const SyscallNumbers = struct {
    openat: u64,
    openat2: u64,
    statx: u64,
    newfstatat: u64,
    readlinkat: u64,
    faccessat: u64,
    execve: u64,
    execveat: u64,
};

pub const NUMBERS: SyscallNumbers = switch (arch) {
    .x86_64 => .{
        .openat = 257,
        .openat2 = 437,
        .statx = 332,
        .newfstatat = 262,
        .readlinkat = 267,
        .faccessat = 269,
        .execve = 59,
        .execveat = 322,
    },
    .aarch64 => .{
        .openat = 56,
        .openat2 = 437,
        .statx = 291,
        .newfstatat = 79,
        .readlinkat = 78,
        .faccessat = 48,
        .execve = 221,
        .execveat = 281,
    },
    .arm => .{
        .openat = 322,
        .openat2 = 437,
        .statx = 397,
        .newfstatat = 327,
        .readlinkat = 332,
        .faccessat = 334,
        .execve = 11,
        .execveat = 387,
    },
    .x86 => .{
        .openat = 295,
        .openat2 = 437,
        .statx = 383,
        .newfstatat = 300,
        .readlinkat = 305,
        .faccessat = 307,
        .execve = 11,
        .execveat = 358,
    },
    else => @compileError("zproot: unsupported architecture"),
};

pub const SYS_OPENAT: u64 = NUMBERS.openat;
pub const SYS_OPENAT2: u64 = NUMBERS.openat2;
pub const SYS_STATX: u64 = NUMBERS.statx;
pub const SYS_NEWFSTATAT: u64 = NUMBERS.newfstatat;
pub const SYS_READLINKAT: u64 = NUMBERS.readlinkat;
pub const SYS_FACCESSAT: u64 = NUMBERS.faccessat;
pub const SYS_EXECVE: u64 = NUMBERS.execve;
pub const SYS_EXECVEAT: u64 = NUMBERS.execveat;

pub fn isPath(nr: u64) bool {
    return nr == SYS_OPENAT or nr == SYS_OPENAT2 or nr == SYS_STATX or
        nr == SYS_NEWFSTATAT or nr == SYS_READLINKAT or nr == SYS_FACCESSAT or
        nr == SYS_EXECVE or nr == SYS_EXECVEAT;
}

pub fn pathArgIndex(nr: u64) u8 {
    if (nr == SYS_EXECVE) return 0;
    return 1;
}

pub fn envpArgIndex(nr: u64) u8 {
    if (nr == SYS_EXECVEAT) return 3;
    return 2;
}

pub fn isExec(nr: u64) bool {
    return nr == SYS_EXECVE or nr == SYS_EXECVEAT;
}
