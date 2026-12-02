const std = @import("std");
const input = @import("input.zig");

const pattern = "roygbv";

pub fn main(init: std.process.Init) !void {
    const in = try input.read(init.io, init.gpa);
    defer init.gpa.free(in);

    var position: usize = 0;
    var steps: usize = 0;

    for (in) |next_stop| {
        const idx = std.mem.indexOfScalar(u8, pattern, next_stop).?;
        const step = (if (position >= idx) @as(usize, 6) else @as(usize, 0)) + idx - position;
        steps += step;
        position = idx;
    }

    std.debug.print("{}\n", .{ steps });
}

