const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const tracer = b.addExecutable(.{
        .name = "zproot",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .link_libc = false,
            .pic = true,
        }),
    });
    tracer.pie = true;

    const loader = b.addExecutable(.{
        .name = "zproot-loader",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/loader/main.zig"),
            .target = target,
            .optimize = .ReleaseSmall,
            .link_libc = false,
            .pic = true,
        }),
    });
    loader.pie = true;

    b.installArtifact(tracer);
    b.installArtifact(loader);

    const unit_tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/path/prefix.zig"),
            .target = b.graph.host,
            .optimize = .Debug,
        }),
    });
    const run_unit_tests = b.addRunArtifact(unit_tests);
    const interp_tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/exec/interp.zig"),
            .target = b.graph.host,
            .optimize = .Debug,
        }),
    });
    const run_interp_tests = b.addRunArtifact(interp_tests);
    const loader_tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/loader/layout.zig"),
            .target = b.graph.host,
            .optimize = .Debug,
        }),
    });
    const run_loader_tests = b.addRunArtifact(loader_tests);
    const test_step = b.step("test", "Run unit tests");
    test_step.dependOn(&run_unit_tests.step);
    test_step.dependOn(&run_interp_tests.step);
    test_step.dependOn(&run_loader_tests.step);
}
