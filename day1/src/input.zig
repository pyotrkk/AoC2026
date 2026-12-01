const std = @import("std");

pub fn read(io: std.Io, alloc: std.mem.Allocator) ![]u32 {
    const file = try std.Io.Dir.cwd().openFile(io, "input.txt", .{});
    defer file.close(io);
    var buf: [4096]u8 = undefined;
    var reader = file.reader(io, &buf);

    var out = std.ArrayList(u32).empty;

    while (try reader.interface.takeDelimiter('\n')) |line| {
        try out.append(alloc, try std.fmt.parseInt(u32, line, 10));
    }

    return out.toOwnedSlice(alloc);
}
