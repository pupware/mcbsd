const std = @import("std");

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
