const types = @import("../common/types.zig");
const ptrace = @import("../trace/ptrace.zig");

const word_size = @sizeOf(usize);

fn poke(pid: types.pid_t, addr: u64, data: usize) !void {
    const ret = ptrace.call(ptrace.PTRACE_POKEDATA, pid, @intCast(addr), data);
    if (!ptrace.ok(ret)) return error.PtraceFailed;
}

pub fn cstring(pid: types.pid_t, addr: u64, str: []const u8) !void {
    var w: usize = 0;
    var i: usize = 0;
    while (i <= str.len) : (i += 1) {
        const byte: u8 = if (i < str.len) str[i] else 0;
        w |= @as(usize, byte) << @intCast((i % word_size) * 8);
        if (i % word_size == word_size - 1 or i == str.len) {
            const base = addr + (i - (i % word_size));
            try poke(pid, base, w);
            w = 0;
        }
    }
}

pub fn word(pid: types.pid_t, addr: u64, data: u64) !void {
    try poke(pid, addr, @truncate(data));
}
