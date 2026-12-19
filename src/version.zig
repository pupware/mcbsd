const std = @import("std");
const config = @import("config.zig");

pub const Download = struct {
    sha1: []const u8,
    size: u64,
    url: []const u8,
    path: ?[]const u8 = null,
};

pub const Downloads = struct {
    client: Download,
};

pub const Os = struct {
    name: ?[]const u8 = null,
    arch: ?[]const u8 = null,
    version: ?[]const u8 = null,
};

pub const Rule = struct {
    action: []const u8,
    os: ?Os = null,
};

pub const LibraryDownloads = struct {
    artifact: ?Download = null,
};
pub const Library = struct {
    name: []const u8,
    downloads: ?LibraryDownloads = null,
    rules: ?[]Rule = null,
};

pub const AssetIndex = struct {
    id: []const u8,
    sha1: []const u8,
    size: u64,
    url: []const u8,
};

pub const Version = struct {
    id: []const u8,
    downloads: Downloads,
    libraries: []Library,
    assetIndex: AssetIndex,
    mainClass: []const u8,
    assets: []const u8,
};
pub fn parse(allocator: std.mem.Allocator, data: []const u8) !std.json.Parsed(Version) {
    return std.json.parseFromSlice(Version, allocator, data, .{ .ignore_unknown_fields = true });
}

pub fn path(allocator: std.mem.Allocator, id: []const u8, extension: []const u8) ![]u8 {
    if (id.len == 0 or std.mem.eql(u8, id, ".") or std.mem.eql(u8, id, "..")) return error.InvalidVersion;
    for (id) |c| {
        if (!std.ascii.isAlphanumeric(c) and c != '.' and c != '-' and c != '_') return error.InvalidVersion;
    }
    return std.fmt.allocPrint(allocator, config.versions ++ "/{s}/{s}.{s}", .{ id, id, extension });
}
