const std = @import("std");
const Translator = @import("translate_c").Translator;

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const raylib_dep = b.dependency("raylib", .{
        .target = target,
        .optimize = optimize,
    });
    const raylib = raylib_dep.artifact("raylib");

    const translate_c = b.dependency("translate_c", .{});
    const translator: Translator = .init(translate_c, .{
        .c_source_file = b.path("src/c.h"),
        .target = target,
        .optimize = optimize,
    });
    translator.addIncludePath(raylib_dep.path("src"));

    const exe = b.addExecutable(.{
        .name = "zig-eq",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "c", .module = translator.mod },
            },
        }),
    });
    exe.root_module.linkLibrary(raylib);
    exe.root_module.addObjectFile(b.path("ct_lib/libContext_Library.a"));

    const tests = b.addTest(.{ .root_module = b.createModule(.{
        .root_source_file = b.path("src/scheduler.zig"),
        .target = target, .optimize = optimize, .link_libc = true,
    }) });
    tests.root_module.addObjectFile(b.path("ct_lib/libContext_Library.a"));
    b.step("test", "Run unit tests").dependOn(&b.addRunArtifact(tests).step);

    b.installArtifact(exe);

    const run_cmd = b.addRunArtifact(exe);
    run_cmd.addPassthruArgs();
    b.step("run", "Run the app").dependOn(&run_cmd.step);

    // Task 1 part 2: foo/goo running on their own stacks
    const task1 = b.addExecutable(.{
        .name = "task1",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/task1.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    task1.root_module.addObjectFile(b.path("ct_lib/libContext_Library.a"));
    b.installArtifact(task1);
    b.step("task1", "Run task 1 part 2").dependOn(&b.addRunArtifact(task1).step);
}
