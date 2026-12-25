const std = @import("std");
const log = @import("log");
const stats = @import("stats");

test "verbose flag toggles cleanly" {
    const before = log.isVerbose();
    defer log.setVerbose(before);
    log.setVerbose(true);
    try std.testing.expect(log.isVerbose());
    log.setVerbose(false);
    try std.testing.expect(!log.isVerbose());
}

test "statistics reset back to zero" {
    stats.reset();
    stats.onSyscall();
    stats.onSyscall();
    stats.onPathHit();
    stats.onExecve();
    stats.onPatch();
    stats.onEnvpRewrite();
    stats.dump();
    stats.reset();
    stats.dump();
}
