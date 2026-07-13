const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});

    const optimize = b.standardOptimizeOption(.{});

    const dvui = b.dependency("dvui", .{
        .target = target,
        .optimize = optimize,
        .backend = .raylib_zig,
    });

    const exe = b.addExecutable(.{
        .name = "screenlight",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/app.zig"),

            .target = target,
            .optimize = optimize,
        }),
    });

    exe.root_module.addImport("dvui", dvui.module("dvui_raylib_zig"));
    exe.use_llvm = true;
    exe.use_lld = true;

    b.installArtifact(exe);

    const run_step = b.step("run", "Run the app");

    const run_cmd = b.addRunArtifact(exe);
    run_step.dependOn(&run_cmd.step);

    run_cmd.step.dependOn(b.getInstallStep());

    if (b.args) |args| {
        run_cmd.addArgs(args);
    }

    const exe_tests = b.addTest(.{
        .root_module = exe.root_module,
    });

    const run_exe_tests = b.addRunArtifact(exe_tests);

    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&run_exe_tests.step);
}
