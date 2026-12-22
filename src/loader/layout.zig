const std = @import("std");

const PT_LOAD: u32 = 1;
const PAGE_SIZE: u64 = 4096;

/// Round a value upward to a power-of-two boundary, returning null on overflow.
pub fn alignUpTo(value: u64, alignment: u64) ?u64 {
    if (alignment == 0 or (alignment & (alignment - 1)) != 0 or
        value > std.math.maxInt(u64) - (alignment - 1)) return null;
    return (value + alignment - 1) & ~(alignment - 1);
}

/// Return the largest effective PT_LOAD alignment, validating ELF alignment
/// constraints. Page alignment is always required by mmap, even when p_align is
/// zero or one. Works for ELF32 and ELF64 program headers.
pub fn loadBiasAlignment(phdrs: anytype) ?u64 {
    var alignment: u64 = PAGE_SIZE;
    for (phdrs) |ph| {
        if (ph.p_type != PT_LOAD) continue;
        const p_align: u64 = @intCast(ph.p_align);
        const p_vaddr: u64 = @intCast(ph.p_vaddr);
        const p_offset: u64 = @intCast(ph.p_offset);
        if (p_align > 1 and
            ((p_align & (p_align - 1)) != 0 or p_vaddr % p_align != p_offset % p_align)) return null;
        if (p_vaddr % PAGE_SIZE != p_offset % PAGE_SIZE) return null;
        alignment = @max(alignment, p_align);
    }
    return alignment;
}

test "PT_LOAD load-bias alignment uses maximum valid p_align" {
    const Phdr = struct { p_type: u32, p_vaddr: u64, p_offset: u64, p_align: u64 };
    const phdrs = [_]Phdr{
        .{ .p_type = PT_LOAD, .p_vaddr = 0x1000, .p_offset = 0, .p_align = PAGE_SIZE },
        .{ .p_type = PT_LOAD, .p_vaddr = 0x20000, .p_offset = 0, .p_align = 0x10000 },
    };
    try std.testing.expectEqual(@as(?u64, 0x10000), loadBiasAlignment(&phdrs));
    try std.testing.expectEqual(@as(?u64, 0x30000), alignUpTo(0x21234, 0x10000));
}

test "PT_LOAD alignment rejects invalid or incongruent p_align" {
    const Phdr = struct { p_type: u32, p_vaddr: u64, p_offset: u64, p_align: u64 };
    const invalid_power = [_]Phdr{
        .{ .p_type = PT_LOAD, .p_vaddr = 0x1000, .p_offset = 0, .p_align = 0x3000 },
    };
    const invalid_congruence = [_]Phdr{
        .{ .p_type = PT_LOAD, .p_vaddr = 0x1000, .p_offset = 0, .p_align = 0x2000 },
    };
    try std.testing.expect(loadBiasAlignment(&invalid_power) == null);
    try std.testing.expect(loadBiasAlignment(&invalid_congruence) == null);
}

test "PT_LOAD alignment accepts ELF32 program headers" {
    const Phdr32 = struct { p_type: u32, p_offset: u32, p_vaddr: u32, p_align: u32 };
    const phdrs = [_]Phdr32{
        .{ .p_type = PT_LOAD, .p_vaddr = 0, .p_offset = 0, .p_align = 0x1000 },
        .{ .p_type = PT_LOAD, .p_vaddr = 0x10000, .p_offset = 0x10000, .p_align = 0x10000 },
    };
    try std.testing.expectEqual(@as(?u64, 0x10000), loadBiasAlignment(&phdrs));
}
