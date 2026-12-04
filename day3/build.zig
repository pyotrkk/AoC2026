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

    const p1_tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/p1.zig"),
            .optimize = optimize,
            .target = target,
        }),
    });

    const p2_tests = b.addTest(.{
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/p2.zig"),
            .optimize = optimize,
            .target = target,
        }),
    });

    const p1_test_run = b.addRunArtifact(p1_tests);
    const p2_test_run = b.addRunArtifact(p2_tests);

    const test_p1_step = b.step("test-p1", "Run part 1 tests");
    test_p1_step.dependOn(&p1_test_run.step);

    const test_p2_step = b.step("test-p2", "Run part 2 tests");
    test_p2_step.dependOn(&p2_test_run.step);

    const test_step = b.step("test", "Run all tests");
    test_step.dependOn(test_p1_step);
    test_step.dependOn(test_p2_step);
}
