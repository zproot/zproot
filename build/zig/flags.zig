const std = @import("std");

/// The loader is staged in nativeLibraryDir and must stay small and
/// position-independent, independent of the tracer's optimization mode.
pub const loader_optimize: std.builtin.OptimizeMode = .ReleaseSmall;

/// Create a freestanding, PIC/PIE module for either tracer or loader.
pub fn createModule(
    b: *std.Build,
    root_source_file: std.Build.LazyPath,
    target: std.Build.ResolvedTarget,
    optimize: std.builtin.OptimizeMode,
) *std.Build.Module {
    return b.createModule(.{
        .root_source_file = root_source_file,
        .target = target,
        .optimize = optimize,
        .link_libc = false,
        .pic = true,
    });
}

/// Create a host module for tests and developer tools with explicit imports.
pub fn createHostModule(
    b: *std.Build,
    root_source_file: std.Build.LazyPath,
    imports: []const std.Build.Module.Import,
) *std.Build.Module {
    return b.createModule(.{
        .root_source_file = root_source_file,
        .target = b.graph.host,
        .optimize = .Debug,
        .imports = imports,
    });
}

/// Add a test binary for a standalone Zig source file to a build step.
pub fn addUnitTest(
    b: *std.Build,
    step: *std.Build.Step,
    root_source_file: std.Build.LazyPath,
    imports: []const std.Build.Module.Import,
) void {
    const t = b.addTest(.{
        .root_module = createHostModule(b, root_source_file, imports),
    });
    const run = b.addRunArtifact(t);
    step.dependOn(&run.step);
}
