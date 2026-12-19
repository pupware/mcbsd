const std = @import("std");
const cli = @import("cli.zig");
const http = @import("http.zig");
const config = @import("config.zig");
const manifest = @import("manifest.zig");
const version = @import("version.zig");
const assets = @import("assets.zig");
const verify = @import("verify.zig");
const libraries = @import("libraries.zig");
const launch = @import("launch.zig");

pub fn main(init: std.process.Init) !void {
    var args = init.minimal.args.iterate();
    _ = args.next();
    var out_buffer: [1024]u8 = undefined;
    var out_writer = std.Io.File.stdout().writer(init.io, &out_buffer);
    const out = &out_writer.interface;
    const arg = args.next() orelse return;
    if (std.mem.eql(u8, arg, "help")) {
        try cli.help(out);
    } else if (std.mem.eql(u8, arg, "fetch")) {
        try fetch(init, out);
    } else if (std.mem.eql(u8, arg, "install")) {
        const query = args.next() orelse return error.NoVersionProvided;
        try setRoot(init);
        try install(init, out, query);
    } else if (std.mem.eql(u8, arg, "list")) {
        try setRoot(init);
        try cli.list(init, out);
    } else if (std.mem.eql(u8, arg, "launch")) {
        const query = args.next() orelse return error.NoVersionProvided;
        try setRoot(init);
        try run(init, query);
    } else if (std.mem.eql(u8, arg, "config")) {
        try cli.config(out);
    }
}

// ensure that the working directory is the executable's directory
fn setRoot(init: std.process.Init) !void {
    const path = try std.process.executableDirPathAlloc(init.io, init.gpa);
    defer init.gpa.free(path);
    try std.process.setCurrentPath(init.io, path);
}

const LoadedManifest = struct {
    data: []u8,
    parsed: std.json.Parsed(manifest.Manifest),

    fn deinit(self: LoadedManifest, allocator: std.mem.Allocator) void {
        self.parsed.deinit();
        allocator.free(self.data);
    }
};

fn loadManifest(init: std.process.Init) !LoadedManifest {
    const data = try http.fetch(init.io, init.gpa, config.manifest);
    errdefer init.gpa.free(data);

    return .{
        .data = data,
        .parsed = try manifest.parse(init.gpa, data),
    };
}
fn fetch(init: std.process.Init, out: *std.Io.Writer) !void {
    const loaded = try loadManifest(init);
    defer loaded.deinit(init.gpa);

    for (loaded.parsed.value.versions) |entry| {
        if (std.mem.eql(u8, entry.type, "release")) {
            try out.print("{s}\n", .{entry.id});
        }
    }
    try out.flush();
}
fn install(init: std.process.Init, out: *std.Io.Writer, query: []const u8) !void {
    const loaded = try loadManifest(init);
    defer loaded.deinit(init.gpa);

    const found = manifest.find(loaded.parsed.value, query) orelse return error.VersionNotFound;
    const ver_data = try http.fetch(init.io, init.gpa, found.url);
    defer init.gpa.free(ver_data);
    const ver = try version.parse(init.gpa, ver_data);
    defer ver.deinit();
    if (!std.mem.eql(u8, ver.value.id, query)) return error.InvalidVersion;

    const path = try version.path(init.gpa, query, "jar");
    defer init.gpa.free(path);
    const json = try version.path(init.gpa, query, "json");
    defer init.gpa.free(json);
    const dir = std.Io.Dir.cwd();
    try dir.createDirPath(init.io, std.fs.path.dirname(path).?);
    dir.deleteFile(init.io, json) catch |err| switch (err) {
        error.FileNotFound => {},
        else => return err,
    };
    const client = ver.value.downloads.client;
    try out.print("{s}\n", .{client.url});
    try out.print("{d}\n", .{client.size});
    try out.print("{s}\n", .{client.sha1});
    try out.flush();

    try http.download(init.io, init.gpa, client.url, path);
    if (!try verify.verify(init.io, path, client.size, client.sha1)) {
        return error.VerificationFailed;
    }
    try libraries.download(init.io, init.gpa, ver.value.libraries);
    try assets.download(init.io, init.gpa, ver.value.assetIndex);
    try dir.writeFile(init.io, .{ .sub_path = json, .data = ver_data });
}

fn run(init: std.process.Init, query: []const u8) !void {
    const path = try version.path(init.gpa, query, "json");
    defer init.gpa.free(path);
    const data = try std.Io.Dir.cwd().readFileAlloc(init.io, path, init.gpa, .unlimited);
    defer init.gpa.free(data);
    const parsed = try version.parse(init.gpa, data);
    defer parsed.deinit();
    if (!std.mem.eql(u8, parsed.value.id, query)) return error.InvalidVersion;

    try launch.run(init, parsed.value);
}
