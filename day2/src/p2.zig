const std = @import("std");
const input = @import("input.zig");

const pattern = "roygbv";
const N = pattern.len;

pub fn main(init: std.process.Init) !void {
    const in = try input.read(init.io, init.gpa);
    defer init.gpa.free(in);

    var counts: [N]usize = @splat(0);
    for (in) |c| {
        const idx = std.mem.indexOfScalar(u8, pattern, c).?;
        counts[idx] += 1;
    }

    var position: usize = 0;
    var steps: usize = 0;
    for (0..in.len) |_| {
        const idx = best(position, counts);
        const step = (if (position >= idx) @as(usize, N) else @as(usize, 0)) + idx - position;

        steps += step;
        position = idx;
        counts[idx] -= 1;
    }

    std.debug.print("{}\n", .{ steps });
}

fn best(position: usize, counts: [N]usize) usize {
    if (counts[position] > 0) return position;
    return best((position + 5) % N, counts);
}
