pub fn WIFEXITED(status: u32) bool {
    return (status & 0x7f) == 0;
}

pub fn WEXITSTATUS(status: u32) u8 {
    return @intCast((status >> 8) & 0xff);
}

pub fn WIFSIGNALED(status: u32) bool {
    const term: u32 = status & 0x7f;
    return term != 0 and term != 0x7f;
}

pub fn WTERMSIG(status: u32) u8 {
    return @intCast(status & 0x7f);
}

pub fn WIFSTOPPED(status: u32) bool {
    return (status & 0xff) == 0x7f;
}

pub fn WSTOPSIG(status: u32) i32 {
    return @intCast((status >> 8) & 0xff);
}
