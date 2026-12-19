const std = @import("std");
const settings = @import("config.zig");
const version = @import("version.zig");

pub fn help(out: *std.Io.Writer) !void {
    try out.writeAll("mcbsd - a lightweight Minecraft launcher for BSD systems\n" ++
        "\n" ++
        "Usage: mcbsd <command> [options]\n" ++
        "\n" ++
        "Commands:\n" ++
        "\tfetch\t\tList available Minecraft versions\n" ++
        "\tinstall\t\tDownload Minecraft and its resources\n" ++
        "\tlist\t\tList installed Minecraft versions\n" ++
        "\tlaunch\t\tRun Minecraft\n" ++
        "\tconfig\t\tShow configuration file contents\n" ++
        "\thelp\t\tShow this help message\n" ++
        "\n" ++
        "Examples:\n" ++
        "\tmcbsd fetch\n" ++
        "\tmcbsd install 1.21.11\n");
    try out.flush();
}

pub fn config(out: *std.Io.Writer) !void {
    try out.writeAll(@embedFile("config.zig"));
    try out.flush();
}

pub fn list(init: std.process.Init, out: *std.Io.Writer) !void {
    const dir = std.Io.Dir.cwd().openDir(init.io, settings.versions, .{ .iterate = true }) catch |err| switch (err) {
        error.FileNotFound => return,
        else => return err,
    };
    defer dir.close(init.io);
    var it = dir.iterate();
    while (try it.next(init.io)) |entry| {
        if (entry.kind != .directory) continue;
        const json = version.path(init.gpa, entry.name, "json") catch |err| switch (err) {
            error.InvalidVersion => continue,
            else => return err,
        };
        defer init.gpa.free(json);
        const jar = try version.path(init.gpa, entry.name, "jar");
        defer init.gpa.free(jar);
        if (!try exists(init.io, json) or !try exists(init.io, jar)) continue;
        try out.print("{s}\n", .{entry.name});
    }
    try out.flush();
}

fn exists(io: std.Io, path: []const u8) !bool {
    const info = std.Io.Dir.cwd().statFile(io, path, .{}) catch |err| switch (err) {
        error.FileNotFound => return false,
        else => return err,
    };
    return info.kind == .file;
}
