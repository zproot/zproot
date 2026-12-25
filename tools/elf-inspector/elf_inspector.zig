const std = @import("std");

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

const PT_LOAD: u32 = 1;
const PT_INTERP: u32 = 3;
const PT_DYNAMIC: u32 = 2;
const magic = [_]u8{ 0x7f, 'E', 'L', 'F' };

pub fn main(init: std.process.Init) !void {
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    const io = init.io;
    const stdout = std.Io.File.stdout();
    const stderr = std.Io.File.stderr();
    if (args.len != 2) {
        try stderr.writeStreamingAll(io, "usage: elf_inspector <elf-file>\n");
        std.process.exit(2);
    }

    const file = try std.Io.Dir.cwd().openFile(io, args[1], .{});
    defer file.close(io);

    var ehdr: Elf64_Ehdr = undefined;
    const n = try file.readPositionalAll(io, std.mem.asBytes(&ehdr), 0);
    if (n < @sizeOf(Elf64_Ehdr)) return error.TruncatedElf;
    if (!std.mem.eql(u8, ehdr.e_ident[0..4], &magic)) return error.NotElf;
    if (ehdr.e_ident[4] != 2) return error.NotElf64;

    var line: [512]u8 = undefined;
    try stdout.writeStreamingAll(io, try std.fmt.bufPrint(&line, "type={d} machine={d} entry=0x{x} phnum={d}\n", .{
        ehdr.e_type, ehdr.e_machine, ehdr.e_entry, ehdr.e_phnum,
    }));

    var i: u16 = 0;
    while (i < ehdr.e_phnum) : (i += 1) {
        const off = ehdr.e_phoff + @as(u64, i) * ehdr.e_phentsize;
        var phdr: Elf64_Phdr = undefined;
        const m = try file.readPositionalAll(io, std.mem.asBytes(&phdr), off);
        if (m < @sizeOf(Elf64_Phdr)) return error.TruncatedProgramHeader;

        switch (phdr.p_type) {
            PT_LOAD => try stdout.writeStreamingAll(io, try std.fmt.bufPrint(&line, "  PT_LOAD off=0x{x} vaddr=0x{x} filesz=0x{x} memsz=0x{x} align=0x{x}\n", .{
                phdr.p_offset, phdr.p_vaddr, phdr.p_filesz, phdr.p_memsz, phdr.p_align,
            })),
            PT_INTERP => {
                if (phdr.p_filesz > 1024) return error.InterpTooLong;
                var interp_buf: [1024]u8 = undefined;
                const r = try file.readPositionalAll(io, interp_buf[0..@intCast(phdr.p_filesz)], phdr.p_offset);
                var len = r;
                while (len > 0 and interp_buf[len - 1] == 0) : (len -= 1) {}
                try stdout.writeStreamingAll(io, try std.fmt.bufPrint(&line, "  PT_INTERP {s}\n", .{interp_buf[0..len]}));
            },
            PT_DYNAMIC => try stdout.writeStreamingAll(io, try std.fmt.bufPrint(&line, "  PT_DYNAMIC off=0x{x} vaddr=0x{x}\n", .{ phdr.p_offset, phdr.p_vaddr })),
            else => {},
        }
    }
}
