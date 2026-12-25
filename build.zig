const std = @import("std");
const flags = @import("build/zig/flags.zig");
const targets = @import("build/targets/targets.zig");

fn srcImport(b: *std.Build, name: []const u8, path: []const u8) std.Build.Module.Import {
    return .{
        .name = name,
        .module = flags.createHostModule(b, b.path(path), &.{}),
    };
}

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const tracer = b.addExecutable(.{
        .name = "zproot",
        .root_module = flags.createModule(b, b.path("src/main.zig"), target, optimize),
    });
    tracer.pie = true;

    const loader = b.addExecutable(.{
        .name = "zproot-loader",
        .root_module = flags.createModule(b, b.path("src/loader/main.zig"), target, flags.loader_optimize),
    });
    loader.pie = true;

    b.installArtifact(tracer);
    b.installArtifact(loader);

    // Named imports let tests and tools reach individual core modules without
    // exposing all of src/main.zig as a side effect.
    const src_imports = [_]std.Build.Module.Import{
        srcImport(b, "cli_args", "src/cli/args.zig"),
        srcImport(b, "syscall_numbers", "src/syscall/numbers.zig"),
        srcImport(b, "status", "src/common/status.zig"),
        srcImport(b, "path_prefix", "src/path/prefix.zig"),
        srcImport(b, "log", "src/diagnostics/log.zig"),
        srcImport(b, "stats", "src/tracing/stats.zig"),
    };

    const test_step = b.step("test", "Run unit tests");
    flags.addUnitTest(b, test_step, b.path("src/path/prefix.zig"), &.{});
    flags.addUnitTest(b, test_step, b.path("src/exec/interp.zig"), &.{});
    flags.addUnitTest(b, test_step, b.path("src/loader/layout.zig"), &.{});
    flags.addUnitTest(b, test_step, b.path("build/targets/targets.zig"), &.{});
    flags.addUnitTest(b, test_step, b.path("test/unit/main.zig"), &src_imports);

    const driver = b.addExecutable(.{
        .name = "path_driver",
        .root_module = flags.createHostModule(b, b.path("test/fuzz/path_driver.zig"), &src_imports),
    });
    const driver_step = b.step("path-driver", "Build the path translation test driver");
    driver_step.dependOn(&b.addInstallArtifact(driver, .{}).step);

    const bench = b.addExecutable(.{
        .name = "path_bench",
        .root_module = flags.createHostModule(b, b.path("test/benchmarks/path_bench.zig"), &src_imports),
    });
    const bench_step = b.step("path-bench", "Build the path translation benchmark");
    bench_step.dependOn(&b.addInstallArtifact(bench, .{}).step);

    // Generate a build-<matrix-name> step for every cross-target in
    // build/ci/matrix.json so local builds match CI exactly.
    const matrix = targets.load(b.graph.io, b.allocator) catch |err| {
        std.debug.print("failed to load build/ci/matrix.json: {}\n", .{err});
        return;
    };
    for (matrix.value.builds) |entry| {
        if (std.mem.eql(u8, entry.target, "native")) continue;
        const query = std.Target.Query.parse(.{ .arch_os_abi = entry.target }) catch |err| {
            std.debug.print("invalid matrix target {s}: {}\n", .{ entry.target, err });
            continue;
        };
        const resolved = b.resolveTargetQuery(query);
        const opt = targets.optimizeFromName(entry.optimize) catch continue;

        const step_name = std.fmt.allocPrint(b.allocator, "build-{s}", .{entry.name}) catch continue;
        const step_desc = std.fmt.allocPrint(b.allocator, "Build for {s}", .{entry.target}) catch continue;
        const step = b.step(step_name, step_desc);

        const t = b.addExecutable(.{
            .name = "zproot",
            .root_module = flags.createModule(b, b.path("src/main.zig"), resolved, opt),
        });
        t.pie = true;
        const l = b.addExecutable(.{
            .name = "zproot-loader",
            .root_module = flags.createModule(b, b.path("src/loader/main.zig"), resolved, flags.loader_optimize),
        });
        l.pie = true;
        const install_t = b.addInstallArtifact(t, .{ .dest_dir = .{ .override = .{ .custom = entry.name } } });
        const install_l = b.addInstallArtifact(l, .{ .dest_dir = .{ .override = .{ .custom = entry.name } } });
        step.dependOn(&install_t.step);
        step.dependOn(&install_l.step);
    }
}
