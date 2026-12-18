const std = @import("std");
const config = @import("config.zig");
const version = @import("version.zig");
const http = @import("http.zig");
const verify = @import("verify.zig");

pub const Asset = struct {
    hash: []const u8,
    size: u64,
};

pub const Index = struct {
    objects: std.json.ArrayHashMap(Asset),
};

pub fn parse(allocator: std.mem.Allocator, data: []const u8) !std.json.Parsed(Index) {
    return std.json.parseFromSlice(Index, allocator, data, .{ .ignore_unknown_fields = true });
}

pub fn download(io: std.Io, allocator: std.mem.Allocator, index: version.AssetIndex) !void {
    const path = try std.fmt.allocPrint(allocator, config.assets ++ "/indexes/{s}.json", .{index.id});
    defer allocator.free(path);

    try std.Io.Dir.cwd().createDirPath(io, config.assets ++ "/indexes");
    try http.download(io, allocator, index.url, path);
    if (!try verify.verify(io, path, index.size, index.sha1)) {
        return error.VerificationFailed;
    }

    const data = try std.Io.Dir.cwd().readFileAlloc(io, path, allocator, .unlimited);
    defer allocator.free(data);

    const parsed = try parse(allocator, data);
    defer parsed.deinit();

    for (parsed.value.objects.map.values()) |asset| {
        if (asset.hash.len != 40) {
            return error.InvalidHash;
        }

        // 2 first symbols of sha1 hash
        const prefix = asset.hash[0..2];

        const url = try std.fmt.allocPrint(allocator, "https://resources.download.minecraft.net/{s}/{s}", .{ prefix, asset.hash });
        defer allocator.free(url);

        const dest = try std.fmt.allocPrint(allocator, config.assets ++ "/objects/{s}/{s}", .{ prefix, asset.hash });
        defer allocator.free(dest);

        if (std.fs.path.dirname(dest)) |parent| {
            try std.Io.Dir.cwd().createDirPath(io, parent);
        }

        try http.download(io, allocator, url, dest);

        if (!try verify.verify(io, dest, asset.size, asset.hash)) {
            return error.VerificationFailed;
        }
    }
}
