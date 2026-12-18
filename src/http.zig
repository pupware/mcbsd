const std = @import("std");

fn requireHttps(url: []const u8) !void {
    if (!std.mem.startsWith(u8, url, "https://")) {
        return error.HttpsRequired;
    }
}

fn request(io: std.Io, allocator: std.mem.Allocator, url: []const u8, writer: *std.Io.Writer) !void {
    var client = std.http.Client{ .allocator = allocator, .io = io };
    defer client.deinit();

    const response = try client.fetch(.{
        .location = .{ .url = url },
        .response_writer = writer,
    });
    if (response.status != .ok) return error.RequestFailed;
}

pub fn fetch(io: std.Io, allocator: std.mem.Allocator, url: []const u8) ![]u8 {
    try requireHttps(url);

    var writer = std.Io.Writer.Allocating.init(allocator);
    defer writer.deinit();

    try request(io, allocator, url, &writer.writer);
    return writer.toOwnedSlice();
}

pub fn download(io: std.Io, allocator: std.mem.Allocator, url: []const u8, path: []const u8) !void {
    try requireHttps(url);

    const file = try std.Io.Dir.cwd().createFile(io, path, .{});
    defer file.close(io);

    var file_buffer: [8192]u8 = undefined;
    var file_writer = std.Io.File.writer(file, io, &file_buffer);
    const writer = &file_writer.interface;

    try request(io, allocator, url, writer);
    try writer.flush();
}
