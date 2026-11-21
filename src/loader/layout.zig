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
/// zero or one.
pub fn loadBiasAlignment(phdrs: anytype) ?u64 {
    var alignment: u64 = PAGE_SIZE;
    for (phdrs) |ph| {
        if (ph.p_type != PT_LOAD) continue;
        if (ph.p_align > 1 and
            ((ph.p_align & (ph.p_align - 1)) != 0 or ph.p_vaddr % ph.p_align != ph.p_offset % ph.p_align)) return null;
        if (ph.p_vaddr % PAGE_SIZE != ph.p_offset % PAGE_SIZE) return null;
        alignment = @max(alignment, ph.p_align);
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
