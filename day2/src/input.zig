const std = @import("std");

pub const Input = []u8;

pub fn read(io: std.Io, alloc: std.mem.Allocator) !Input {
    const file = try std.Io.Dir.cwd().openFile(io, "input.txt", .{});
    defer file.close(io);

    var buf: [4096]u8 = undefined;
    var reader = file.reader(io, &buf);

    const out = try reader.interface.allocRemaining(alloc, .unlimited);
    return alloc.realloc(out, out.len - 1);
}
