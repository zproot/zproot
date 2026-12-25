const std = @import("std");
const linux = std.os.linux;
const builtin = @import("builtin");

const args = @import("cli/args.zig");
const types = @import("common/types.zig");
const status = @import("common/status.zig");
const ptrace = @import("trace/ptrace.zig");
const regs = @import("regs/regs.zig");
const memory_read = @import("memory/read.zig");
const memory_write = @import("memory/write.zig");
const seccomp = @import("seccomp/sigsys.zig");
const path = @import("path/prefix.zig");
const syscalls = @import("syscall/numbers.zig");
const sig = @import("signal/numbers.zig");
const fork = @import("exec/fork.zig");
const execve = @import("exec/execve.zig");
const interp = @import("exec/interp.zig");
const stats = @import("tracing/stats.zig");
const log = @import("diagnostics/log.zig");
const compat = @import("compat/android.zig");
const sandbox = @import("sandbox/loader.zig");

const word_size = @sizeOf(usize);

fn rewriteEnvp(
    pid: types.pid_t,
    orig_envp: u64,
    scratch_top: u64,
    extra_var: []const u8,
) !u64 {
    var count: usize = 0;
    while (count < 256) : (count += 1) {
        const ptr_addr = orig_envp + count * word_size;
        const w = memory_read.word(pid, ptr_addr) catch break;
        if (w == 0) break;
    }

    var extra_buf: [1024]u8 = undefined;
    if (extra_var.len + 1 > extra_buf.len) return error.EnvVarTooLong;
    @memcpy(extra_buf[0..extra_var.len], extra_var);
    extra_buf[extra_var.len] = 0;
    const extra_slice = extra_buf[0 .. extra_var.len + 1];

    try memory_write.cstring(pid, scratch_top, extra_slice[0..extra_var.len]);

    const extra_region: u64 = (extra_slice.len + word_size - 1) & ~@as(u64, word_size - 1);
    var ptr_array_addr = scratch_top + extra_region;
    ptr_array_addr = (ptr_array_addr + word_size - 1) & ~@as(u64, word_size - 1);

    var i: usize = 0;
    while (i < count) : (i += 1) {
        const w = memory_read.word(pid, orig_envp + i * word_size) catch 0;
        try memory_write.word(pid, ptr_array_addr + i * word_size, w);
    }
    try memory_write.word(pid, ptr_array_addr + count * word_size, scratch_top);
    try memory_write.word(pid, ptr_array_addr + (count + 1) * word_size, 0);

    return ptr_array_addr;
}

pub fn main(init: std.process.Init) !void {
    const argv = try init.minimal.args.toSlice(init.arena.allocator());
    const opts = args.parse(argv) catch |err| {
        std.log.err("invalid arguments: {}; usage: zproot [--rootfs <path>] [--loader <path>] [--patched <path>] [--verbose] [--stats] <program> [args...]", .{err});
        return;
    };

    log.setVerbose(opts.verbose);
    stats.reset();

    if (opts.rootfs) |rootfs| {
        if (!path.setRootfs(rootfs)) {
            std.log.err("rootfs path too long or unsafe: {s}", .{rootfs});
            return;
        }
    }

    if (opts.loader) |loader| {
        const loader_z = try init.arena.allocator().dupeZ(u8, loader);
        if (builtin.os.tag == .linux and !sandbox.isExecutable(loader_z.ptr)) {
            std.log.err("loader not executable: {s}", .{loader});
            return;
        }
    }

    if (opts.verbose) {
        log.trace("rootfs={s} compat_android={} abi={s}", .{
            path.rootfs(),
            compat.is_android,
            @tagName(builtin.cpu.arch),
        });
    }

    const pid = fork.doFork() catch |e| {
        std.log.err("fork failed: {}", .{e});
        return;
    };

    if (pid == 0) {
        _ = ptrace.call(ptrace.PTRACE_TRACEME, 0, 0, 0);
        // Rebuild a NUL-terminated argv array for execve.
        var child_args: std.ArrayList(?[*:0]const u8) = .empty;
        defer child_args.deinit(init.gpa);
        for (opts.program_args) |arg| {
            const z = try init.arena.allocator().dupeZ(u8, arg);
            try child_args.append(init.gpa, z.ptr);
        }
        try child_args.append(init.gpa, null);
        const exec_argv: [*:null]const ?[*:0]const u8 = @ptrCast(child_args.items.ptr);
        execve.execvpZ(child_args.items[0].?, exec_argv);
    }

    var st: u32 = 0;
    _ = linux.syscall4(.wait4, @intCast(pid), @intFromPtr(&st), 0, 0);

    var entering = true;
    var path_buf: [4096]u8 = undefined;
    var new_path_buf: [4096]u8 = undefined;
    var patched_buf: [4096]u8 = undefined;
    var interp_buf: [512]u8 = undefined;
    var real_interp_buf: [1024]u8 = undefined;
    var env_buf: [1024]u8 = undefined;

    while (true) {
        _ = ptrace.call(ptrace.PTRACE_SYSCALL, pid, 0, 0);
        _ = linux.syscall4(.wait4, @intCast(pid), @intFromPtr(&st), 0, 0);

        if (status.WIFEXITED(st)) break;
        if (!status.WIFSTOPPED(st)) {
            entering = !entering;
            continue;
        }

        const s = status.WSTOPSIG(st);

        if (s == sig.SIGSYS) {
            seccomp.handle(pid) catch |e| {
                std.log.warn("SIGSYS failed: {}", .{e});
            };
            continue;
        }

        if (s != sig.SIGTRAP) {
            _ = ptrace.call(
                ptrace.PTRACE_SYSCALL,
                pid,
                0,
                @intCast(@as(u32, @intCast(s))),
            );
            _ = linux.syscall4(.wait4, @intCast(pid), @intFromPtr(&st), 0, 0);
            if (status.WIFEXITED(st)) break;
            if (!status.WIFSTOPPED(st)) {
                entering = !entering;
                continue;
            }
        }

        if (entering) {
            const r = regs.get(pid) catch {
                entering = !entering;
                continue;
            };
            const nr = r.nr();
            stats.onSyscall();
            log.trace("syscall nr={d}", .{nr});
            if (syscalls.isPath(nr)) {
                const idx = syscalls.pathArgIndex(nr);
                const path_addr = r.arg(idx);
                const p = memory_read.cstring(pid, path_addr, &path_buf) catch "<read failed>";
                log.trace("  path={s}", .{p});

                if (path.rootfs_len > 0 and path.shouldPrefix(p)) {
                    if (path.build(&new_path_buf, p)) |new_path| {
                        stats.onPathHit();
                        var target_path: []const u8 = new_path;

                        if (syscalls.isExec(nr)) {
                            stats.onExecve();
                            const new_path_z: [*:0]const u8 = @ptrCast(new_path.ptr);
                            if (interp.locate(new_path_z)) |info| {
                                var use_interp_rewrite = false;
                                if (opts.patched) |prepatched| {
                                    if (prepatched.len + 1 <= patched_buf.len) {
                                        @memcpy(patched_buf[0..prepatched.len], prepatched);
                                        patched_buf[prepatched.len] = 0;
                                        target_path = patched_buf[0..prepatched.len];
                                    } else {
                                        std.log.warn("execve: --patched path too long", .{});
                                    }
                                } else if (opts.loader) |_| {
                                    const suffix = ".zproot";
                                    if (new_path.len + suffix.len + 1 <= patched_buf.len) {
                                        @memcpy(patched_buf[0..new_path.len], new_path);
                                        @memcpy(patched_buf[new_path.len .. new_path.len + suffix.len], suffix);
                                        patched_buf[new_path.len + suffix.len] = 0;
                                        const patched_z: [*:0]const u8 = @ptrCast(&patched_buf);

                                        _ = interp.patch(new_path_z, patched_z, info, opts.loader.?) catch |e| {
                                            std.log.warn("execve: patch failed: {}", .{e});
                                            entering = !entering;
                                            continue;
                                        };
                                        stats.onPatch();
                                        target_path = patched_buf[0 .. new_path.len + suffix.len];
                                        use_interp_rewrite = true;
                                    } else {
                                        std.log.warn("execve: patched path too long", .{});
                                    }
                                } else {
                                    std.log.info("execve: dynamic binary, no --loader", .{});
                                }

                                if (use_interp_rewrite or opts.patched != null) {
                                    if (opts.loader != null) {
                                        if (interp.readInterp(new_path_z, info, &interp_buf)) |interp_name| {
                                            if (std.fmt.bufPrint(&real_interp_buf, "{s}{s}", .{ path.rootfs(), interp_name })) |ri| {
                                                if (std.fmt.bufPrint(&env_buf, "ZPROOT_REAL_INTERP={s}", .{ri})) |es| {
                                                    const env_scratch = r.sp() - 65536;
                                                    const orig_envp = r.arg(syscalls.envpArgIndex(nr));
                                                    if (rewriteEnvp(pid, orig_envp, env_scratch, es)) |new_envp| {
                                                        regs.setArg(pid, syscalls.envpArgIndex(nr), new_envp) catch {
                                                            std.log.warn("execve: setarg envp failed", .{});
                                                        };
                                                        stats.onEnvpRewrite();
                                                        std.log.info("execve: patched {s} interp={s}", .{ p, ri });
                                                    } else |e| {
                                                        std.log.warn("execve: envp rewrite failed: {}", .{e});
                                                    }
                                                } else |_| {
                                                    std.log.warn("execve: env too long", .{});
                                                }
                                            } else |_| {
                                                std.log.warn("execve: real interp path too long", .{});
                                            }
                                        } else |_| {
                                            std.log.warn("execve: could not read PT_INTERP string", .{});
                                        }
                                    }
                                }
                            } else |_| {
                                std.log.info("execve: static binary", .{});
                            }
                        }

                        const scratch = r.sp() - 8192;
                        memory_write.cstring(pid, scratch, target_path) catch {
                            std.log.err("write failed for {s}", .{p});
                            entering = !entering;
                            continue;
                        };
                        regs.setArg(pid, idx, scratch) catch {
                            std.log.err("setregs failed for {s}", .{p});
                            entering = !entering;
                            continue;
                        };
                    }
                }
            }
        }
        entering = !entering;
    }

    if (opts.stats) stats.dump();
    if (status.WIFEXITED(st)) {
        const code: u8 = @intCast(status.WEXITSTATUS(st));
        std.log.info("child exited with {d}", .{code});
        std.process.exit(code);
    }
    if (status.WIFSIGNALED(st)) {
        std.process.exit(@intCast(128 + status.WTERMSIG(st)));
    }
}
