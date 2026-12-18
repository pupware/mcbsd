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
        try install(init, out, query);
    } else if (std.mem.eql(u8, arg, "launch")) {
        const query = args.next() orelse return error.NoVersionProvided;
        try run(init, query);
    }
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
    try std.Io.Dir.cwd().createDirPath(init.io, config.root);
    const loaded = try loadManifest(init);
    defer loaded.deinit(init.gpa);

    const found = manifest.find(loaded.parsed.value, query) orelse return error.VersionNotFound;
    const ver_data = try http.fetch(init.io, init.gpa, found.url);
    defer init.gpa.free(ver_data);
    const ver = try version.parse(init.gpa, ver_data);
    defer ver.deinit();

    const client = ver.value.downloads.client;
    try out.print("{s}\n", .{client.url});
    try out.print("{d}\n", .{client.size});
    try out.print("{s}\n", .{client.sha1});
    try out.flush();

    try http.download(init.io, init.gpa, client.url, config.client);
    if (!try verify.verify(init.io, config.client, client.size, client.sha1)) {
        return error.VerificationFailed;
    }

    try libraries.download(init.io, init.gpa, ver.value.libraries);
    try assets.download(init.io, init.gpa, ver.value.assetIndex);
}

fn run(init: std.process.Init, query: []const u8) !void {
    const loaded = try loadManifest(init);
    defer loaded.deinit(init.gpa);

    const ver = manifest.find(loaded.parsed.value, query) orelse return error.VersionNotFound;
    const data = try http.fetch(init.io, init.gpa, ver.url);
    defer init.gpa.free(data);

    const parsed = try version.parse(init.gpa, data);
    defer parsed.deinit();

    try launch.run(init, parsed.value);
}
