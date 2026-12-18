const std = @import("std");

pub fn size(io: std.Io, path: []const u8, expected_size: u64) !bool {
    const file = try std.Io.Dir.cwd().openFile(io, path, .{});
    defer file.close(io);
    const file_info = try std.Io.File.stat(file, io);
    return file_info.size == expected_size;
}

pub fn sha1(io: std.Io, path: []const u8, expected_sha1: []const u8) !bool {
    const file = try std.Io.Dir.cwd().openFile(io, path, .{});
    defer file.close(io);

    var reader_buffer: [8192]u8 = undefined;
    var buffer: [8192]u8 = undefined;
    var file_reader = file.reader(io, &reader_buffer);

    var hasher = std.crypto.hash.Sha1.init(.{});

    while (true) {
        const n = try file_reader.interface.readSliceShort(&buffer);
        if (n == 0) {
            break;
        }

        hasher.update(buffer[0..n]);
    }

    var digest: [20]u8 = undefined;
    hasher.final(&digest);

    const hex = std.fmt.bytesToHex(digest, .lower);
    return std.mem.eql(u8, &hex, expected_sha1);
}

pub fn verify(io: std.Io, path: []const u8, expected_size: u64, expected_sha1: []const u8) !bool {
    if (!try size(io, path, expected_size)) {
        return false;
    }
    return sha1(io, path, expected_sha1);
}
