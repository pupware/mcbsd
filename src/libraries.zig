const std = @import("std");
const config = @import("config.zig");
const version = @import("version.zig");
const http = @import("http.zig");
const verify = @import("verify.zig");

// use system-provided lwjgl instead of mojang's bundled binaries
pub fn allowed(lib: version.Library) bool {
    if (std.mem.startsWith(u8, lib.name, "org.lwjgl:")) {
        return false;
    }

    const rules = lib.rules orelse return true;
    var result = false;

    for (rules) |rule| {
        if (rule.os) |os| {
            if (os.name) |name| {
                if (!std.mem.eql(u8, name, "freebsd")) {
                    continue;
                }
            }

            if (os.arch) |arch| {
                if (!std.mem.eql(u8, arch, "x86_64")) {
                    continue;
                }
            }

            if (os.version != null) {
                continue;
            }

            result = std.mem.eql(u8, rule.action, "allow");
        }
    }
    return result;
}

pub fn download(io: std.Io, allocator: std.mem.Allocator, libs: []const version.Library) !void {
    for (libs) |lib| {
        if (!allowed(lib)) {
            continue;
        }

        const downloads = lib.downloads orelse continue;
        const artifact = downloads.artifact orelse continue;
        const path = artifact.path orelse continue;

        const dest = try std.fs.path.join(allocator, &.{ config.libraries, path });
        defer allocator.free(dest);

        if (std.fs.path.dirname(dest)) |parent| {
            try std.Io.Dir.cwd().createDirPath(io, parent);
        }

        try http.download(io, allocator, artifact.url, dest);

        if (!try verify.verify(io, dest, artifact.size, artifact.sha1)) {
            return error.VerificationFailed;
        }
    }
}
