const std = @import("std");
const linux = std.os.linux;
const builtin = @import("builtin");
const layout = @import("layout.zig");

const PT_LOAD: u32 = 1;
const ET_DYN: u16 = 3;
const PF_X: u32 = 1;
const PF_W: u32 = 2;
const PF_R: u32 = 4;

const PROT_NONE: usize = 0;
const PROT_READ: usize = 1;
const PROT_WRITE: usize = 2;
const PROT_EXEC: usize = 4;
const MAP_PRIVATE: usize = 0x02;
const MAP_ANONYMOUS: usize = 0x20;
const MAP_FAILED_BOUND: isize = -4095;
const PAGE_SIZE: u64 = 4096;
const MAX_PHDRS: usize = 128;
const MAX_INTERP_SPAN: u64 = 128 * 1024 * 1024;
const AT_NULL: u64 = 0;
const AT_BASE: u64 = 7;

const AT_FDCWD: usize = @bitCast(@as(isize, -100));
const is_64 = @sizeOf(usize) == 8;

const Elf32_Ehdr = extern struct {
    e_ident: [16]u8,
    e_type: u16,
    e_machine: u16,
    e_version: u32,
    e_entry: u32,
    e_phoff: u32,
    e_shoff: u32,
    e_flags: u32,
    e_ehsize: u16,
    e_phentsize: u16,
    e_phnum: u16,
    e_shentsize: u16,
    e_shnum: u16,
    e_shstrndx: u16,
};

const Elf32_Phdr = extern struct {
    p_type: u32,
    p_offset: u32,
    p_vaddr: u32,
    p_paddr: u32,
    p_filesz: u32,
    p_memsz: u32,
    p_flags: u32,
    p_align: u32,
};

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

const RawEhdr = if (is_64) Elf64_Ehdr else Elf32_Ehdr;
const RawPhdr = if (is_64) Elf64_Phdr else Elf32_Phdr;

const Ehdr = struct {
    e_type: u16,
    e_machine: u16,
    e_version: u32,
    e_entry: u64,
    e_phoff: u64,
    e_ehsize: u16,
    e_phentsize: u16,
    e_phnum: u16,
};

const Phdr = struct {
    p_type: u32,
    p_flags: u32,
    p_offset: u64,
    p_vaddr: u64,
    p_filesz: u64,
    p_memsz: u64,
    p_align: u64,
};

fn exitNow(code: u8) noreturn {
    _ = linux.syscall1(.exit_group, @as(usize, code));
    unreachable;
}

fn syscallFailed(result: usize) bool {
    const signed: isize = @bitCast(result);
    return signed < 0 and signed >= MAP_FAILED_BOUND;
}

fn openRead(path: [*:0]const u8) ?i32 {
    const result = linux.syscall3(.openat, AT_FDCWD, @intFromPtr(path), 0);
    if (syscallFailed(result)) return null;
    return @intCast(result);
}

fn closeFd(fd: i32) void {
    _ = linux.syscall1(.close, @intCast(fd));
}

fn preadSome(fd: i32, address: usize, length: usize, offset: u64) ?usize {
    const result = linux.syscall6(
        .pread64,
        @intCast(fd),
        address,
        length,
        @intCast(offset),
        0,
        0,
    );
    if (syscallFailed(result)) return null;
    return result;
}

fn readExact(fd: i32, destination: []u8, offset: u64) bool {
    var done: usize = 0;
    while (done < destination.len) {
        const n = preadSome(fd, @intFromPtr(destination.ptr) + done, destination.len - done, offset + done) orelse return false;
        if (n == 0) return false;
        done += n;
    }
    return true;
}

fn alignDown(value: u64) u64 {
    return value & ~(PAGE_SIZE - 1);
}

fn alignUp(value: u64) ?u64 {
    if (value > std.math.maxInt(u64) - (PAGE_SIZE - 1)) return null;
    return (value + PAGE_SIZE - 1) & ~(PAGE_SIZE - 1);
}

fn addChecked(a: u64, b: u64) ?u64 {
    return std.math.add(u64, a, b) catch null;
}

fn expectedMachine() u16 {
    return switch (builtin.cpu.arch) {
        .aarch64 => 183,
        .x86_64 => 62,
        .arm => 40,
        .x86 => 3,
        else => 0,
    };
}

fn envpFromStack(sp: usize) ?[*]?[*:0]u8 {
    const stack: [*]usize = @ptrFromInt(sp);
    const argc = stack[0];
    if (argc > 4096) return null;
    return @ptrCast(@alignCast(&stack[1 + argc + 1]));
}

fn findEnv(envp: [*]?[*:0]u8, key: []const u8) ?[*:0]const u8 {
    var i: usize = 0;
    while (i < 4096) : (i += 1) {
        const entry = envp[i] orelse return null;
        const value = std.mem.span(entry);
        if (value.len > key.len and value[key.len] == '=' and
            std.mem.eql(u8, value[0..key.len], key))
        {
            return @ptrCast(entry + key.len + 1);
        }
    }
    return null;
}

fn auxvFromStack(sp: usize) ?[*]usize {
    const stack: [*]usize = @ptrFromInt(sp);
    const argc = stack[0];
    if (argc > 4096) return null;
    const envp: [*]?[*:0]u8 = @ptrCast(@alignCast(&stack[1 + argc + 1]));
    var count: usize = 0;
    while (count < 4096 and envp[count] != null) : (count += 1) {}
    if (count == 4096) return null;
    const after_env: [*]usize = @ptrCast(envp);
    return @ptrCast(@alignCast(&after_env[count + 1]));
}

fn readEhdr(fd: i32) ?Ehdr {
    var raw: RawEhdr = undefined;
    if (!readExact(fd, std.mem.asBytes(&raw), 0)) return null;
    if (raw.e_ident[0] != 0x7f or raw.e_ident[1] != 'E' or
        raw.e_ident[2] != 'L' or raw.e_ident[3] != 'F') return null;
    if (raw.e_ident[4] != (if (is_64) 2 else 1)) return null;
    if (raw.e_ident[5] != 1 or raw.e_ident[6] != 1) return null;
    if (raw.e_type != ET_DYN or raw.e_version != 1) return null;
    if (raw.e_ehsize != @sizeOf(RawEhdr) or raw.e_phentsize != @sizeOf(RawPhdr)) return null;
    if (raw.e_phnum == 0 or raw.e_phnum > MAX_PHDRS) return null;
    if (raw.e_machine != expectedMachine()) return null;
    return .{
        .e_type = raw.e_type,
        .e_machine = raw.e_machine,
        .e_version = raw.e_version,
        .e_entry = raw.e_entry,
        .e_phoff = raw.e_phoff,
        .e_ehsize = raw.e_ehsize,
        .e_phentsize = raw.e_phentsize,
        .e_phnum = raw.e_phnum,
    };
}

fn readPhdrs(fd: i32, header: Ehdr, out: []Phdr) ?[]Phdr {
    const phdr_bytes = std.math.mul(u64, header.e_phnum, @as(u64, @sizeOf(RawPhdr))) catch return null;
    const phdr_end = std.math.add(u64, header.e_phoff, phdr_bytes) catch return null;
    if (phdr_end > 16 * 1024 * 1024) return null;

    const count = @as(usize, header.e_phnum);
    if (out.len < count) return null;
    if (is_64) {
        var raw: [MAX_PHDRS]Elf64_Phdr = undefined;
        const used = raw[0..count];
        if (!readExact(fd, std.mem.sliceAsBytes(used), header.e_phoff)) return null;
        for (used, 0..) |ph, i| {
            out[i] = .{
                .p_type = ph.p_type,
                .p_flags = ph.p_flags,
                .p_offset = ph.p_offset,
                .p_vaddr = ph.p_vaddr,
                .p_filesz = ph.p_filesz,
                .p_memsz = ph.p_memsz,
                .p_align = ph.p_align,
            };
        }
    } else {
        var raw: [MAX_PHDRS]Elf32_Phdr = undefined;
        const used = raw[0..count];
        if (!readExact(fd, std.mem.sliceAsBytes(used), header.e_phoff)) return null;
        for (used, 0..) |ph, i| {
            out[i] = .{
                .p_type = ph.p_type,
                .p_flags = ph.p_flags,
                .p_offset = ph.p_offset,
                .p_vaddr = ph.p_vaddr,
                .p_filesz = ph.p_filesz,
                .p_memsz = ph.p_memsz,
                .p_align = ph.p_align,
            };
        }
    }
    return out[0..count];
}

fn segmentProt(flags: u32) usize {
    var prot: usize = PROT_NONE;
    if (flags & PF_R != 0) prot |= PROT_READ;
    if (flags & PF_W != 0) prot |= PROT_WRITE;
    if (flags & PF_X != 0) prot |= PROT_EXEC;
    return prot;
}

fn mapAnonymous(length: usize) ?usize {
    const result = if (is_64) linux.syscall6(
        .mmap,
        0,
        length,
        PROT_READ | PROT_WRITE,
        MAP_PRIVATE | MAP_ANONYMOUS,
        std.math.maxInt(usize),
        0,
    ) else linux.syscall6(
        .mmap2,
        0,
        length,
        PROT_READ | PROT_WRITE,
        MAP_PRIVATE | MAP_ANONYMOUS,
        std.math.maxInt(usize),
        0,
    );
    if (syscallFailed(result)) return null;
    return result;
}

fn unmap(address: usize, length: usize) bool {
    const result = linux.syscall2(.munmap, address, length);
    return !syscallFailed(result);
}

fn protect(address: usize, length: usize, prot: usize) bool {
    const result = linux.syscall3(.mprotect, address, length, prot);
    return !syscallFailed(result);
}

fn mapRealInterpreter(fd: i32, header: *const Ehdr, phdrs: []const Phdr) ?struct { start: usize, bias: u64 } {
    const alignment = layout.loadBiasAlignment(phdrs) orelse return null;
    if (alignment > MAX_INTERP_SPAN) return null;
    var min_page: u64 = std.math.maxInt(u64);
    var max_page: u64 = 0;
    var load_count: usize = 0;

    for (phdrs) |ph| {
        if (ph.p_type != PT_LOAD) continue;
        if (ph.p_filesz > ph.p_memsz) return null;
        const end = addChecked(ph.p_vaddr, ph.p_memsz) orelse return null;
        if (ph.p_memsz == 0) continue;
        const end_page = alignUp(end) orelse return null;
        const start_page = alignDown(ph.p_vaddr);
        min_page = @min(min_page, start_page);
        max_page = @max(max_page, end_page);
        load_count += 1;
    }
    if (load_count == 0 or max_page <= min_page) return null;
    const span = max_page - min_page;
    if (span > MAX_INTERP_SPAN or span > @as(u64, std.math.maxInt(usize))) return null;
    const reservation_size = addChecked(span, alignment) orelse return null;
    if (reservation_size > @as(u64, std.math.maxInt(usize))) return null;
    const reservation = mapAnonymous(@intCast(reservation_size)) orelse return null;
    const base = @as(u64, reservation);
    if (base < min_page) {
        _ = unmap(reservation, @intCast(reservation_size));
        return null;
    }
    const bias_candidate = base - min_page;
    const bias = layout.alignUpTo(bias_candidate, alignment) orelse {
        _ = unmap(reservation, @intCast(reservation_size));
        return null;
    };
    const start_u64 = addChecked(bias, min_page) orelse {
        _ = unmap(reservation, @intCast(reservation_size));
        return null;
    };
    if (start_u64 > @as(u64, std.math.maxInt(usize))) {
        _ = unmap(reservation, @intCast(reservation_size));
        return null;
    }
    const start = @as(usize, @intCast(start_u64));
    const end_u64 = addChecked(start_u64, span) orelse {
        _ = unmap(reservation, @intCast(reservation_size));
        return null;
    };
    if (end_u64 > @as(u64, std.math.maxInt(usize))) {
        _ = unmap(reservation, @intCast(reservation_size));
        return null;
    }
    const reservation_end = addChecked(base, reservation_size) orelse {
        _ = unmap(reservation, @intCast(reservation_size));
        return null;
    };
    if (start_u64 < base or end_u64 > reservation_end or (start_u64 - base) % PAGE_SIZE != 0) {
        _ = unmap(reservation, @intCast(reservation_size));
        return null;
    }
    const prefix_len = start_u64 - base;
    const suffix_len = reservation_end - end_u64;
    if (suffix_len != 0 and !unmap(@intCast(end_u64), @intCast(suffix_len))) {
        _ = unmap(reservation, @intCast(reservation_size));
        return null;
    }
    if (prefix_len != 0 and !unmap(reservation, @intCast(prefix_len))) {
        _ = unmap(reservation, @intCast(reservation_size));
        return null;
    }
    if (bias % alignment != 0) {
        _ = unmap(start, @intCast(span));
        return null;
    }

    for (phdrs) |ph| {
        if (ph.p_type != PT_LOAD or ph.p_filesz == 0) continue;
        const offset_in_mapping = ph.p_vaddr - min_page;
        const destination = std.math.add(usize, start, @intCast(offset_in_mapping)) catch return null;
        const length: usize = @intCast(ph.p_filesz);
        if (!readExact(fd, @as([*]u8, @ptrFromInt(destination))[0..length], ph.p_offset)) return null;
    }

    // Anonymous pages start zeroed, so bytes in p_memsz beyond p_filesz are the ELF BSS.
    // Apply the union of segment permissions to each page to handle page-sharing segments.
    if (!protect(start, @intCast(span), PROT_NONE)) return null;
    var page_offset: u64 = 0;
    while (page_offset < span) {
        const virtual_page = min_page + page_offset;
        var prot: usize = PROT_NONE;
        for (phdrs) |ph| {
            if (ph.p_type != PT_LOAD or ph.p_memsz == 0) continue;
            const segment_start = alignDown(ph.p_vaddr);
            const segment_end = alignUp(addChecked(ph.p_vaddr, ph.p_memsz) orelse return null) orelse return null;
            if (virtual_page >= segment_start and virtual_page < segment_end) prot |= segmentProt(ph.p_flags);
        }
        if (prot != PROT_NONE) {
            const address = start + @as(usize, @intCast(page_offset));
            if (!protect(address, @intCast(PAGE_SIZE), prot)) return null;
        }
        page_offset += PAGE_SIZE;
    }

    const entry = addChecked(bias, header.e_entry) orelse return null;
    if (entry < start_u64 or entry >= end_u64 or entry > @as(u64, std.math.maxInt(usize))) return null;
    return .{ .start = start, .bias = bias };
}

fn transferToInterpreter(entry: usize, initial_sp: usize) noreturn {
    if (builtin.cpu.arch == .aarch64) {
        asm volatile (
            \\ mov sp, %[initial_sp]
            \\ br %[entry]
            :
            : [initial_sp] "r" (initial_sp),
              [entry] "r" (entry),
            : .{ .memory = true });
    } else if (builtin.cpu.arch == .x86_64) {
        asm volatile (
            \\ mov %[initial_sp], %rsp
            \\ jmp *%[entry]
            :
            : [initial_sp] "r" (initial_sp),
              [entry] "r" (entry),
            : .{ .memory = true });
    } else if (builtin.cpu.arch == .arm) {
        asm volatile (
            \\ mov sp, %[initial_sp]
            \\ bx %[entry]
            :
            : [initial_sp] "r" (initial_sp),
              [entry] "r" (entry),
            : .{ .memory = true });
    } else if (builtin.cpu.arch == .x86) {
        asm volatile (
            \\ mov %[initial_sp], %esp
            \\ jmp *%[entry]
            :
            : [initial_sp] "r" (initial_sp),
              [entry] "r" (entry),
            : .{ .memory = true });
    }
    unreachable;
}

pub export fn loaderMain(initial_sp: usize) callconv(.c) noreturn {
    if (@as(u64, initial_sp) % 16 != 0) exitNow(126);
    const envp = envpFromStack(initial_sp) orelse exitNow(127);
    const real_interp = findEnv(envp, "ZPROOT_REAL_INTERP") orelse exitNow(127);
    const fd = openRead(real_interp) orelse exitNow(127);
    defer closeFd(fd);

    const header = readEhdr(fd) orelse exitNow(127);
    var phdr_storage: [MAX_PHDRS]Phdr = undefined;
    const phdrs = readPhdrs(fd, header, &phdr_storage) orelse exitNow(127);

    const loaded = mapRealInterpreter(fd, &header, phdrs) orelse exitNow(127);
    const auxv = auxvFromStack(initial_sp) orelse exitNow(127);
    var saw_base = false;
    var i: usize = 0;
    while (i < 256) : (i += 1) {
        const kind = auxv[i * 2];
        if (kind == AT_NULL) break;
        if (kind == AT_BASE) {
            auxv[i * 2 + 1] = @intCast(loaded.bias);
            saw_base = true;
        }
    }
    if (!saw_base) exitNow(127);

    const entry = std.math.add(u64, loaded.bias, header.e_entry) catch exitNow(127);
    closeFd(fd);
    transferToInterpreter(@intCast(entry), initial_sp);
}

pub export fn _start() callconv(.naked) noreturn {
    if (builtin.cpu.arch == .aarch64) {
        asm volatile (
            \\ mov x0, sp
            \\ b loaderMain
        );
    } else if (builtin.cpu.arch == .x86_64) {
        asm volatile (
            \\ mov %rsp, %rdi
            \\ jmp loaderMain
        );
    } else if (builtin.cpu.arch == .arm) {
        asm volatile (
            \\ mov r0, sp
            \\ b loaderMain
        );
    } else if (builtin.cpu.arch == .x86) {
        asm volatile (
            \\ mov %esp, %eax
            \\ and $-16, %esp
            \\ push %eax
            \\ call loaderMain
        );
    } else {
        @compileError("PT_INTERP loader does not support this architecture");
    }
}
