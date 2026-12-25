pub const pid_t = i32;

pub const iovec = extern struct {
    iov_base: ?*anyopaque,
    iov_len: usize,
};

/// AArch64 PTRACE_GETREGSET/NT_PRSTATUS layout (user_pt_regs).
pub const user_pt_regs = extern struct {
    regs: [31]u64,
    sp: u64,
    pc: u64,
    pstate: u64,
};

/// x86_64 PTRACE_GETREGS layout (user_regs_struct).
pub const user_regs_struct = extern struct {
    r15: u64,
    r14: u64,
    r13: u64,
    r12: u64,
    rbp: u64,
    rbx: u64,
    r11: u64,
    r10: u64,
    r9: u64,
    r8: u64,
    rax: u64,
    rcx: u64,
    rdx: u64,
    rsi: u64,
    rdi: u64,
    orig_rax: u64,
    rip: u64,
    cs: u64,
    eflags: u64,
    rsp: u64,
    ss: u64,
    fs_base: u64,
    gs_base: u64,
    ds: u64,
    es: u64,
    fs: u64,
    gs: u64,
};

/// ARM EABI PTRACE_GETREGS layout (struct pt_regs: r0..r15, cpsr, ORIG_r0).
pub const user_regs_arm = extern struct {
    uregs: [18]u32,

    pub fn nr(self: @This()) u64 {
        return self.uregs[7];
    }

    pub fn arg(self: @This(), i: u8) u64 {
        return self.uregs[i];
    }

    pub fn sp(self: @This()) u64 {
        return self.uregs[13];
    }

    pub fn pc(self: @This()) u64 {
        return self.uregs[15];
    }
};

/// i386 PTRACE_GETREGS layout (struct user_regs_struct).
pub const user_regs_i386 = extern struct {
    ebx: u32,
    ecx: u32,
    edx: u32,
    esi: u32,
    edi: u32,
    ebp: u32,
    eax: u32,
    xds: u32,
    xes: u32,
    xfs: u32,
    xgs: u32,
    orig_eax: u32,
    eip: u32,
    xcs: u32,
    eflags: u32,
    esp: u32,
    xss: u32,

    pub fn nr(self: @This()) u64 {
        return self.orig_eax;
    }

    pub fn arg(self: @This(), i: u8) u64 {
        return switch (i) {
            0 => self.ebx,
            1 => self.ecx,
            2 => self.edx,
            3 => self.esi,
            4 => self.edi,
            5 => self.ebp,
            else => unreachable,
        };
    }

    pub fn sp(self: @This()) u64 {
        return self.esp;
    }

    pub fn pc(self: @This()) u64 {
        return self.eip;
    }
};
