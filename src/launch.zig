const std = @import("std");
const config = @import("config.zig");
const version = @import("version.zig");
const libraries = @import("libraries.zig");

pub fn classpath(allocator: std.mem.Allocator, client: []const u8, libs: []const version.Library) ![]u8 {
    var writer = std.Io.Writer.Allocating.init(allocator);
    defer writer.deinit();

    try writer.writer.writeAll(client);

    for (libs) |lib| {
        if (!libraries.allowed(lib)) {
            continue;
        }
        const downloads = lib.downloads orelse continue;
        const artifact = downloads.artifact orelse continue;
        const path = artifact.path orelse continue;

        try writer.writer.print(":{s}/{s}", .{ config.libraries, path });
    }

    try writer.writer.print(":{s}", .{config.lwjgl.jars});
    return writer.toOwnedSlice();
}

pub fn run(init: std.process.Init, ver: version.Version) !void {
    const client = try version.path(init.gpa, ver.id, "jar");
    defer init.gpa.free(client);
    const file = try std.Io.Dir.cwd().openFile(init.io, client, .{});
    file.close(init.io);
    const cp = try classpath(init.gpa, client, ver.libraries);
    defer init.gpa.free(cp);
    const argv = [_][]const u8{
        config.java,

        "-Xms512M",
        std.fmt.comptimePrint("-Xmx{d}M", .{config.memory}),

        "-Djava.library.path=" ++
            config.lwjgl.natives ++ ":" ++ config.prefix ++ "/lib",

        "-Dorg.lwjgl.librarypath=" ++
            config.lwjgl.natives ++ ":" ++ config.prefix ++ "/lib",

        "-cp",
        cp,

        ver.mainClass,
        "--username",
        "Player",
        "--version",
        ver.id,
        "--gameDir",
        config.root,
        "--assetsDir",
        config.assets,
        "--assetIndex",
        ver.assetIndex.id,
        "--accessToken",
        "0",
        "--uuid",
        "00000000000000000000000000000000",
        "--versionType",
        "mcbsd",
    };
    var child = try std.process.spawn(init.io, .{
        .argv = &argv,
        .stdin = .inherit,
        .stdout = .inherit,
        .stderr = .inherit,
    });

    _ = try child.wait(init.io);
}
