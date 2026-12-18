const std = @import("std");

pub const Latest = struct {
    release: []const u8,
    snapshot: []const u8,
};

pub const Version = struct {
    id: []const u8,
    type: []const u8,
    url: []const u8,
};

pub const Manifest = struct {
    latest: Latest,
    versions: []Version,
};

pub fn parse(allocator: std.mem.Allocator, data: []const u8) !std.json.Parsed(Manifest) {
    return std.json.parseFromSlice(Manifest, allocator, data, .{ .ignore_unknown_fields = true });
}

pub fn find(manifest: Manifest, id: []const u8) ?Version {
    for (manifest.versions) |version| {
        if (std.mem.eql(u8, version.id, id)) return version;
    }
    return null;
}
