const builtin = @import("builtin");
const arch = builtin.cpu.arch;

const arm64 = arch == .aarch64;
const amd64 = arch == .x86_64;
const arm32 = arch == .arm;
const x86_32 = arch == .x86;

comptime {
    if (!arm64 and !amd64 and !arm32 and !x86_32) {
        @compileError("zproot: unsupported architecture");
    }
}

pub const SYS_OPENAT: u64 = if (amd64) 257 else if (arm64) 56 else if (arm32) 322 else 295;
pub const SYS_OPENAT2: u64 = 437;
pub const SYS_STATX: u64 = if (amd64) 332 else if (arm64) 291 else if (arm32) 397 else 383;
pub const SYS_NEWFSTATAT: u64 = if (amd64) 262 else if (arm64) 79 else if (arm32) 327 else 300;
pub const SYS_READLINKAT: u64 = if (amd64) 267 else if (arm64) 78 else if (arm32) 332 else 305;
pub const SYS_FACCESSAT: u64 = if (amd64) 269 else if (arm64) 48 else if (arm32) 334 else 307;
pub const SYS_EXECVE: u64 = if (amd64) 59 else if (arm64) 221 else 11;
pub const SYS_EXECVEAT: u64 = if (amd64) 322 else if (arm64) 281 else if (arm32) 387 else 358;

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
