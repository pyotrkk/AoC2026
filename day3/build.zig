const std = @import("std");

const day = 3;

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const p1 = b.addExecutable(.{
        .name = b.fmt("AoC day {} part 1", .{ day }),
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/p1.zig"),
            .optimize = optimize,
            .target = target,
        }),
    });

    const p2 = b.addExecutable(.{
        .name = b.fmt("AoC day {} part 2", .{ day }),
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/p2.zig"),
            .optimize = optimize,
            .target = target,
        }),
    });

    b.installArtifact(p1);
    b.installArtifact(p2);

    const p1_step = b.step("p1", "Run part 1");
    const p1_run = b.addRunArtifact(p1);
    p1_step.dependOn(&p1_run.step);

    const p2_step = b.step("p2", "Run part 2");
    const p2_run = b.addRunArtifact(p2);
    p2_step.dependOn(&p2_run.step);
}
