const std = @import("std");
const builtin = @import("builtin");
const linux = std.os.linux;

const PT_LOAD: u32 = 1;
const PT_INTERP: u32 = 3;

const O_RDONLY: usize = 0;
const O_WRONLY: usize = 1;
const O_CREAT: usize = 0x40;
const O_EXCL: usize = 0x80;
const O_CLOEXEC: usize = 0x80000;
const O_NOFOLLOW: usize = 0x20000;

const AT_FDCWD: usize = @bitCast(@as(isize, -100));
const PAGE_SIZE: u64 = 4096;
const MAX_PHDRS: u16 = 256;
const MAX_PATH_SLOT: usize = 512;

const Elf64_Ehdr = extern struct {
    e_ident: [16]u8,
    e_type: u16,
    e_machine: u16,
    e_version: u32,
    e_entry: u64,
    e_phoff: u64,
    e_shoff: u64,
    e_flags: u32,
    e_ehsize: u16,
    e_phentsize: u16,
    e_phnum: u16,
    e_shentsize: u16,
    e_shnum: u16,
    e_shstrndx: u16,
};

const Elf64_Phdr = extern struct {
    p_type: u32,
    p_flags: u32,
    p_offset: u64,
    p_vaddr: u64,
    p_paddr: u64,
    p_filesz: u64,
    p_memsz: u64,
    p_align: u64,
};

pub const InterpInfo = struct {
    phdr_offset: u64,
    interp_offset: u64,
    interp_size: u64,
    last_load_end: u64,
};

pub const PatchResult = struct {
    used_new_location: bool,
    new_offset: u64,
};

fn openRead(path: [*:0]const u8) !i32 {
    const result = linux.syscall3(.openat, AT_FDCWD, @intFromPtr(path), O_RDONLY | O_CLOEXEC);
    const signed: isize = @bitCast(result);
    if (signed < 0) return error.OpenFailed;
    return @intCast(signed);
}

fn closeFd(fd: i32) bool {
    const result = linux.syscall1(.close, @intCast(fd));
    const signed: isize = @bitCast(result);
    return signed >= 0;
}

fn unlinkPath(path: [*:0]const u8) void {
    _ = linux.syscall3(.unlinkat, AT_FDCWD, @intFromPtr(path), 0);
}

fn openTemporarySibling(dst: [*:0]const u8, path_buf: *[4096]u8) !struct { fd: i32, path: [*:0]const u8 } {
    const dst_slice = std.mem.span(dst);
    const parent_end = if (std.mem.lastIndexOfScalar(u8, dst_slice, '/')) |slash| slash + 1 else 0;
    const parent = dst_slice[0..parent_end];
    const pid = linux.syscall0(.getpid);
    var attempt: usize = 0;
    while (attempt < 128) : (attempt += 1) {
        const name = std.fmt.bufPrint(path_buf, "{s}.zproot-tmp-{d}-{d}", .{ parent, pid, attempt }) catch return error.PathTooLong;
        if (name.len >= path_buf.len) return error.PathTooLong;
        path_buf[name.len] = 0;
        const result = linux.syscall4(
            .openat,
            AT_FDCWD,
            @intFromPtr(path_buf),
            O_WRONLY | O_CREAT | O_EXCL | O_CLOEXEC | O_NOFOLLOW,
            @as(usize, 0o755),
        );
        const signed: isize = @bitCast(result);
        if (signed == -17) continue; // EEXIST: try the next private sibling name.
        if (signed < 0) return error.CreateFailed;
        return .{ .fd = @intCast(signed), .path = @ptrCast(path_buf) };
    }
    return error.CreateFailed;
}

fn preadFd(fd: i32, buf: []u8, off: u64) !usize {
    const result = linux.syscall6(.pread64, @intCast(fd), @intFromPtr(buf.ptr), buf.len, @intCast(off), 0, 0);
    const signed: isize = @bitCast(result);
    if (signed < 0) return error.ReadFailed;
    return @intCast(signed);
}

fn pwriteFd(fd: i32, buf: []const u8, off: u64) !usize {
    const result = linux.syscall6(.pwrite64, @intCast(fd), @intFromPtr(buf.ptr), buf.len, @intCast(off), 0, 0);
    const signed: isize = @bitCast(result);
    if (signed < 0) return error.WriteFailed;
    return @intCast(signed);
}

fn readAtFully(fd: i32, buf: []u8, offset: u64) !void {
    var done: usize = 0;
    while (done < buf.len) {
        const position = std.math.add(u64, offset, @intCast(done)) catch return error.OffsetOverflow;
        const count = try preadFd(fd, buf[done..], position);
        if (count == 0) return error.TruncatedFile;
        done += count;
    }
}

fn writeAtFully(fd: i32, buf: []const u8, offset: u64) !void {
    var done: usize = 0;
    while (done < buf.len) {
        const position = std.math.add(u64, offset, @intCast(done)) catch return error.OffsetOverflow;
        const count = try pwriteFd(fd, buf[done..], position);
        if (count == 0) return error.ShortWrite;
        done += count;
    }
}

fn ftruncate(fd: i32, size: u64) !void {
    const result = linux.syscall2(.ftruncate, @intCast(fd), @intCast(size));
    const signed: isize = @bitCast(result);
    if (signed < 0) return error.TruncateFailed;
}

fn checkedRangeEnd(offset: u64, size: u64) !u64 {
    return std.math.add(u64, offset, size) catch error.OffsetOverflow;
}

fn validElfHeader(header: *const Elf64_Ehdr) bool {
    return header.e_ident[0] == 0x7f and header.e_ident[1] == 'E' and
        header.e_ident[2] == 'L' and header.e_ident[3] == 'F' and
        header.e_ident[4] == 2 and header.e_ident[5] == 1 and
        header.e_version == 1 and header.e_ehsize == @as(u16, @sizeOf(Elf64_Ehdr)) and
        header.e_phentsize == @as(u16, @sizeOf(Elf64_Phdr)) and
        header.e_phnum > 0 and header.e_phnum <= MAX_PHDRS;
}

pub fn locate(path: [*:0]const u8) !InterpInfo {
    const fd = try openRead(path);
    defer _ = closeFd(fd);

    var ehdr: Elf64_Ehdr = undefined;
    try readAtFully(fd, std.mem.asBytes(&ehdr), 0);
    if (!validElfHeader(&ehdr)) return error.BadElf;

    const phdr_table_size = std.math.mul(u64, ehdr.e_phnum, @as(u64, @sizeOf(Elf64_Phdr))) catch return error.BadPhdr;
    _ = try checkedRangeEnd(ehdr.e_phoff, phdr_table_size);

    var interp_found = false;
    var interp_phdr_off: u64 = 0;
    var interp_off: u64 = 0;
    var interp_size: u64 = 0;
    var last_end: u64 = 0;

    var ph_i: u16 = 0;
    while (ph_i < ehdr.e_phnum) : (ph_i += 1) {
        const ph_index_offset = std.math.mul(u64, ph_i, @as(u64, @sizeOf(Elf64_Phdr))) catch return error.BadPhdr;
        const off = std.math.add(u64, ehdr.e_phoff, ph_index_offset) catch return error.BadPhdr;
        var ph: Elf64_Phdr = undefined;
        try readAtFully(fd, std.mem.asBytes(&ph), off);

        if (ph.p_type == PT_INTERP) {
            if (interp_found or ph.p_filesz == 0 or ph.p_filesz > MAX_PATH_SLOT) return error.BadInterp;
            _ = try checkedRangeEnd(ph.p_offset, ph.p_filesz);
            interp_phdr_off = off;
            interp_off = ph.p_offset;
            interp_size = ph.p_filesz;
            interp_found = true;
        }
        if (ph.p_type == PT_LOAD) {
            const end = try checkedRangeEnd(ph.p_offset, ph.p_filesz);
            if (end > last_end) last_end = end;
        }
    }

    if (!interp_found) return error.NoInterp;
    return .{
        .phdr_offset = interp_phdr_off,
        .interp_offset = interp_off,
        .interp_size = interp_size,
        .last_load_end = last_end,
    };
}

pub fn patch(
    src: [*:0]const u8,
    dst: [*:0]const u8,
    info: InterpInfo,
    new_interp: []const u8,
) !PatchResult {
    if (std.mem.eql(u8, std.mem.span(src), std.mem.span(dst))) return error.SameSourceAndDestination;
    if (info.interp_size == 0 or info.interp_size > MAX_PATH_SLOT) return error.BadInterpSize;
    if (new_interp.len + 1 > MAX_PATH_SLOT) return error.InterpreterPathTooLong;

    const interp_end = try checkedRangeEnd(info.interp_offset, info.interp_size);
    const phdr_end = try checkedRangeEnd(info.phdr_offset, @as(u64, @sizeOf(Elf64_Phdr)));

    const src_fd = try openRead(src);
    defer _ = closeFd(src_fd);
    var temp_buf: [4096]u8 = undefined;
    const temporary = try openTemporarySibling(dst, &temp_buf);
    const dst_fd = temporary.fd;
    var temp_open = true;
    var temp_exists = true;
    defer {
        if (temp_open) _ = closeFd(dst_fd);
        if (temp_exists) unlinkPath(temporary.path);
    }

    var buffer: [65536]u8 = undefined;
    var offset: u64 = 0;
    while (true) {
        const count = try preadFd(src_fd, &buffer, offset);
        if (count == 0) break;
        try writeAtFully(dst_fd, buffer[0..count], offset);
        offset = try checkedRangeEnd(offset, count);
    }
    const file_size = offset;
    if (interp_end > file_size or phdr_end > file_size) return error.BadElfBounds;

    var slot: [MAX_PATH_SLOT]u8 = [_]u8{0} ** MAX_PATH_SLOT;
    if (new_interp.len + 1 <= info.interp_size) {
        @memcpy(slot[0..new_interp.len], new_interp);
        try writeAtFully(dst_fd, slot[0..@intCast(info.interp_size)], info.interp_offset);
        try syncAndReplace(dst_fd, dst, temporary.path, &temp_open);
        temp_exists = false;
        return .{ .used_new_location = false, .new_offset = info.interp_offset };
    }

    const append_off = std.math.add(u64, file_size, PAGE_SIZE - 1) catch return error.OffsetOverflow;
    const aligned_off = append_off & ~(PAGE_SIZE - 1);
    const new_size = new_interp.len + 1;
    @memcpy(slot[0..new_interp.len], new_interp);
    try writeAtFully(dst_fd, slot[0..new_size], aligned_off);

    var ph: Elf64_Phdr = undefined;
    try readAtFully(src_fd, std.mem.asBytes(&ph), info.phdr_offset);
    if (ph.p_type != PT_INTERP) return error.BadInterpHeader;
    ph.p_offset = aligned_off;
    ph.p_filesz = @intCast(new_size);
    ph.p_memsz = @intCast(new_size);
    try writeAtFully(dst_fd, std.mem.asBytes(&ph), info.phdr_offset);

    const new_file_size = try checkedRangeEnd(aligned_off, @intCast(new_size));
    if (new_file_size > file_size) try ftruncate(dst_fd, new_file_size);

    try syncAndReplace(dst_fd, dst, temporary.path, &temp_open);
    temp_exists = false;
    return .{ .used_new_location = true, .new_offset = aligned_off };
}

fn syncAndReplace(fd: i32, dst: [*:0]const u8, temporary: [*:0]const u8, is_open: *bool) !void {
    const sync_result = linux.syscall1(.fsync, @intCast(fd));
    const sync_error: isize = @bitCast(sync_result);
    if (sync_error < 0) return error.SyncFailed;
    const close_result = linux.syscall1(.close, @intCast(fd));
    const close_error: isize = @bitCast(close_result);
    is_open.* = false;
    if (close_error < 0) return error.CloseFailed;
    const rename_result = linux.syscall4(
        .renameat,
        AT_FDCWD,
        @intFromPtr(temporary),
        AT_FDCWD,
        @intFromPtr(dst),
    );
    const rename_error: isize = @bitCast(rename_result);
    if (rename_error < 0) return error.AtomicReplaceFailed;
}

pub fn readInterp(path: [*:0]const u8, info: InterpInfo, buf: []u8) ![]u8 {
    if (info.interp_size == 0 or info.interp_size > buf.len) return error.BufferTooSmall;
    _ = try checkedRangeEnd(info.interp_offset, info.interp_size);

    const fd = try openRead(path);
    defer _ = closeFd(fd);

    const size: usize = @intCast(info.interp_size);
    try readAtFully(fd, buf[0..size], info.interp_offset);
    if (std.mem.indexOfScalar(u8, buf[0..size], 0)) |end| return buf[0..end];
    return error.NoNull;
}

test "ELF header validation rejects unsupported and malformed layouts" {
    var header = std.mem.zeroes(Elf64_Ehdr);
    header.e_ident[0] = 0x7f;
    header.e_ident[1] = 'E';
    header.e_ident[2] = 'L';
    header.e_ident[3] = 'F';
    header.e_ident[4] = 2;
    header.e_ident[5] = 1;
    header.e_type = 3;
    header.e_version = 1;
    header.e_ehsize = @intCast(@sizeOf(Elf64_Ehdr));
    header.e_phentsize = @intCast(@sizeOf(Elf64_Phdr));
    header.e_phnum = 1;
    try std.testing.expect(validElfHeader(&header));

    header.e_ident[4] = 1;
    try std.testing.expect(!validElfHeader(&header));
    header.e_ident[4] = 2;
    header.e_phentsize = 1;
    try std.testing.expect(!validElfHeader(&header));
}

test "patching a hard-link alias leaves source bytes intact" {
    if (builtin.os.tag != .linux) return;
    const pid = linux.syscall0(.getpid);
    var src_buf: [128]u8 = undefined;
    var dst_buf: [128]u8 = undefined;
    const src_name = try std.fmt.bufPrint(&src_buf, "/tmp/zproot-hardlink-{d}-src", .{pid});
    const dst_name = try std.fmt.bufPrint(&dst_buf, "/tmp/zproot-hardlink-{d}-dst", .{pid});
    src_buf[src_name.len] = 0;
    dst_buf[dst_name.len] = 0;
    const src: [*:0]const u8 = @ptrCast(&src_buf);
    const dst: [*:0]const u8 = @ptrCast(&dst_buf);
    defer unlinkPath(src);
    defer unlinkPath(dst);

    const create_result = linux.syscall4(.openat, AT_FDCWD, @intFromPtr(src), O_WRONLY | O_CREAT | O_EXCL | O_CLOEXEC, @as(usize, 0o600));
    const create_error: isize = @bitCast(create_result);
    if (create_error < 0) return error.TestFixtureCreateFailed;
    const fixture_fd: i32 = @intCast(create_error);
    var original: [96]u8 = [_]u8{0x5a} ** 96;
    try writeAtFully(fixture_fd, &original, 0);
    try std.testing.expect(closeFd(fixture_fd));

    const link_result = linux.syscall5(.linkat, AT_FDCWD, @intFromPtr(src), AT_FDCWD, @intFromPtr(dst), 0);
    const link_error: isize = @bitCast(link_result);
    if (link_error < 0) return error.TestHardLinkFailed;

    const info = InterpInfo{ .phdr_offset = 0, .interp_offset = 16, .interp_size = 32, .last_load_end = original.len };
    _ = try patch(src, dst, info, "/replacement-loader.so");

    const source_fd = try openRead(src);
    defer _ = closeFd(source_fd);
    var source_after: [96]u8 = undefined;
    try readAtFully(source_fd, &source_after, 0);
    try std.testing.expectEqualSlices(u8, &original, &source_after);

    const dst_fd = try openRead(dst);
    defer _ = closeFd(dst_fd);
    var dest_after: [96]u8 = undefined;
    try readAtFully(dst_fd, &dest_after, 0);
    try std.testing.expectEqualSlices(u8, original[0..16], dest_after[0..16]);
    try std.testing.expectEqualStrings("/replacement-loader.so", std.mem.sliceTo(dest_after[16..48], 0));
    try std.testing.expectEqualSlices(u8, original[48..], dest_after[48..]);
}
